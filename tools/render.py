#!/usr/bin/env python3
from pathlib import Path
import argparse
import os
import shutil
import subprocess
import tempfile
import sys

ROOT = Path(__file__).resolve().parents[1]
PARTS = ["full", "glass", "hybrid", "vowel", "pad", "bass", "kick", "snare",
         "hats", "wood", "swell", "straight", "broken", "halftime", "shuffle", "tresillo",
         "whoosh", "click", "impact", "shimmer"]


def render(part, *, force=False, mp3=False):
    cli = os.environ.get('SCLANG') or shutil.which('sclang') or '/Applications/SuperCollider.app/Contents/MacOS/sclang'
    if not Path(cli).is_file():
        sys.exit('Set SCLANG to the full path to the sclang executable.')
    output = ROOT / 'build'
    output.mkdir(exist_ok=True)
    wav = output / (part + '.wav')
    if wav.exists() and not force:
        sys.exit(f'{wav} already exists. Use --force to replace it.')
    print(f'Rendering {part}...', flush=True)
    with tempfile.TemporaryDirectory(dir=output) as tmp:
        scratch = Path(tmp) / wav.name
        env = dict(os.environ, DIFFRACTION_PART=part, DIFFRACTION_CLI='1',
                   DIFFRACTION_WAV=str(scratch))
        try:
            proc = subprocess.run([cli, '-D', str(ROOT / 'Diffraction.scd')],
                                  cwd=ROOT, env=env, stdout=subprocess.PIPE,
                                  stderr=subprocess.STDOUT, text=True, timeout=120)
        except subprocess.TimeoutExpired as err:
            sys.exit(f'sclang did not finish. Check the score in the IDE.\n{err.stdout!s}')
        if proc.returncode or 'ERROR:' in proc.stdout or 'FAILURE IN SERVER' in proc.stdout or not scratch.is_file():
            sys.exit(proc.stdout)
        scratch.replace(wav)
    if mp3 and part != 'analysis':
        dest = ROOT / 'media' / (part + '.mp3')
        subprocess.run(['ffmpeg', '-v', 'error', '-y' if force else '-n', '-i', str(wav),
                        '-map_metadata', '-1', '-metadata', 'title=Diffraction / ' + part.title(),
                        '-c:a', 'libmp3lame', '-b:a', '192k', str(dest)], check=True)
    print(wav.relative_to(ROOT), flush=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description="Render one score or a bank of listening examples with sclang and scsynth.")
    parser.add_argument('part', nargs='?', choices=PARTS+['all', 'analysis'], default='full')
    parser.add_argument('--mp3', action='store_true', help='Also encode listening copies in media/')
    parser.add_argument('--force', action='store_true', help='Replace previous renders of these parts')
    args = parser.parse_args()
    for part in PARTS if args.part == 'all' else [args.part]:
        render(part, force=args.force, mp3=args.mp3)
