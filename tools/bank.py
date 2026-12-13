#!/usr/bin/env python3
import argparse
from collections import Counter
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import wave

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"
PUBLIC = ROOT / "site/public"
SOUNDS = PUBLIC / "sounds"
RATE = 48000
PATTERNS = dict(straight=120, broken=110, halftime=142, shuffle=96, tresillo=106)


def bounce(args):
    exe = os.getenv("SCLANG") or shutil.which("sclang") or "/Applications/SuperCollider.app/Contents/MacOS/sclang"
    env = os.environ.copy()
    for key in ("BANK_PATCH", "BANK_MIDI"):
        env.pop(key, None)
    if args.patch:
        env["BANK_PATCH"] = args.patch
    if args.midi is not None:
        env["BANK_MIDI"] = str(args.midi)
    log = BUILD / "bank.log"
    with log.open("w") as stream:
        result = subprocess.run([exe, "-D", str(ROOT / "library/render.scd")],
                                stdout=stream, stderr=subprocess.STDOUT, timeout=210, env=env)
    data = log.read_text()
    if result.returncode or "ERROR:" in data or "FAILURE IN SERVER" in data:
        sys.exit("Render failed. See build/bank.log for details.")


def peaks(audio):
    groups = 144
    padded = np.pad(np.abs(audio).max(axis=1), (0, -len(audio) % groups))
    return np.rint(padded.reshape(groups, -1).max(axis=1)*100).astype(int).tolist()


def record(path, audio):
    pcm = np.rint(audio * 8388607).astype('<i4')
    buf = pcm.view('u1').reshape(-1, 4)[:, :3].tobytes()
    with wave.open(str(path), "wb") as out:
        out.setnchannels(2)
        out.setsampwidth(3)
        out.setframerate(RATE)
        out.writeframes(buf)


def prepare(raw, uid):
    assert np.isfinite(raw).all(), uid
    energy = np.abs(raw).max(axis=1)
    pk = energy.max()
    assert .006 < pk < 2 and energy[-9600:].max() < 1e-5, (uid, pk, energy[-9600:].max())
    active = np.where(energy > pk*0.0001)[0]
    assert active[0] < RATE*0.2, (uid, active[0])
    start = max(0,active[0]-96)
    end = min(len(raw),active[-1]+1680)
    out = raw[start:end].copy()
    out *= (10**(-3/20))/pk
    out[-480:] *= np.linspace(1,0,480)[:,None]
    assert np.max(np.abs(out),axis=0).min() > 1e-5, uid
    return out


def info(path, audio):
    return dict(url="/sounds/"+path.name, duration=round(len(audio)/RATE,4), wave=peaks(audio),
                peakTime=round(int(np.abs(audio).max(axis=1).argmax())/RATE,5),
                bytes=path.stat().st_size, sha256=sha256(path.read_bytes()).hexdigest())


def main():
    cmd = argparse.ArgumentParser(description="Bounce the SuperCollider bank to individual stereo 24-bit WAVs and an offline catalog.")
    cmd.add_argument("--patch", help="Render one preset to build/ without changing the catalog")
    cmd.add_argument("--midi", type=int, choices=range(24,85), metavar="24..84")
    args = cmd.parse_args()
    if args.midi is not None and not (args.patch or "").startswith(("inst-", "note-")):
        cmd.error("--midi needs a pitched --patch")
    BUILD.mkdir(exist_ok=True)
    if not args.patch and any(not (BUILD/(name+".wav")).exists() for name in PATTERNS):
        sys.exit("Render the five rhythms with python3 tools/render.py all first.")
    bounce(args)
    rows = (BUILD / "bank.tsv").read_text().splitlines()
    subprocess.run(["ffmpeg","-v","error","-y","-i",str(BUILD/"bank.wav"),
                    "-c:a","pcm_f32le","-f","f32le",str(BUILD/"bank.f32")],check=True)
    raw = np.memmap(BUILD/"bank.f32", dtype="<f4", mode="r")
    assert abs(len(raw)-len(rows)*RATE*10)<=256
    catalog = []
    SOUNDS.mkdir(parents=True,exist_ok=True)
    for i,row in enumerate(rows):
        uid,name,family,patch,note,parameters = row.split("\t")
        assert re.fullmatch(r"[a-z0-9-]+",uid)
        params = dict((k,float(v)) for k,v in (kv.split("=") for kv in parameters.split()))
        prefix = uid.split("-")[0]
        category = {"inst":"instrument","note":"note"}.get(prefix,"sfx")
        slot = raw[i*RATE*10:(i+1)*RATE*10].reshape(-1,2)
        audio = prepare(slot,uid)
        if args.patch:
            suffix = "-"+str(args.midi) if args.midi is not None else ""
            dest = BUILD/(uid+suffix+".wav")
            record(dest,audio)
            print(dest.relative_to(ROOT))
            return
        dest = SOUNDS/(uid+".wav")
        record(dest,audio)
        group = {"ui":"Interface","material":"Materials","motion":"Motion","inst":"Instruments","note":"Notes","foley":"Foley"}[prefix]
        file = {"ui":"interface","inst":"instruments","note":"instruments"}.get(prefix,prefix)
        catalog.append(dict(id=uid,name=name,type=category,group=group,family=family,
                            patch=patch,midi=int(note) if note!="-" else None,
                            params=params, source="library/"+file+".scd",**info(dest,audio)))
    for name,bpm in PATTERNS.items():
        uid = "beat-"+name
        dest = SOUNDS/(uid+".wav")
        shutil.copyfile(BUILD/(name+".wav"),dest)
        buf = subprocess.check_output(["ffmpeg","-v","error","-i",str(dest),"-f","f32le","-"])
        audio = np.frombuffer(buf,dtype="<f4").reshape(-1,2)
        catalog.append(dict(id=uid,name=name.title() if name!="halftime" else "Half-time",type="rhythm",
                            group="Rhythms",family="Drum patterns",patch=name,bpm=bpm,midi=None,
                            params=dict(bpm=bpm),source="audio/presets.scd",**info(dest,audio)))
    for key in ("id","url","sha256"):
        assert len({r[key] for r in catalog}) == len(catalog), f"Duplicate {key}"
    counts=Counter(r["type"] for r in catalog)
    assert counts == dict(sfx=216,instrument=64,note=12,rhythm=5),counts
    (PUBLIC/"catalog.json").write_text(json.dumps(catalog,separators=(',',':'))+"\n")
    print(dict(counts),len(catalog),"unique files")


if __name__ == "__main__":
    main()
