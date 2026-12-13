#!/usr/bin/env python3
from pathlib import Path
import hashlib
import json
import wave
from render import PARTS,ROOT
from collections import Counter


def check(wav):
    with wave.open(str(wav),'rb') as audio:
        assert (audio.getframerate(),audio.getsampwidth(),audio.getnchannels()) == (48000,3,2),wav.name
        length=audio.getnframes()
        data=audio.readframes(length)
        assert len(data)==length*6 and any(data),wav.name
        return length/48000


if __name__=='__main__':
    public=ROOT/'site/public'
    rows=json.loads((public/'catalog.json').read_text())
    for key in ['id','sha256','url']:
        assert len({r[key] for r in rows})==len(rows)==317,key
    for row in rows:
        path=public/row['url'].lstrip('/')
        assert abs(check(path)-row['duration'])<.00006,path
        assert hashlib.sha256(path.read_bytes()).hexdigest()==row['sha256'],path
        assert (ROOT/row['source']).exists()
    print(Counter(r['type'] for r in rows))
    for name in PARTS:
        path=ROOT/'build'/(name+'.wav')
        if path.exists():
            seconds=check(path)
            if name=='full':
                assert abs(seconds-40.50933)<.001,seconds
        assert (ROOT/'media'/(name+'.mp3')).stat().st_size>1000
    print('Every bundled recording passed its file checks.')
