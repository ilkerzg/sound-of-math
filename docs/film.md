# Rendering Diffraction

The renderer uses macOS, Metal, Xcode Command Line Tools, Avenir Next and Helvetica Neue. Install SuperCollider, Python 3.9+, Node.js 22 and FFmpeg with libx264 and AAC. Run these commands from the repository root.

```sh
python3 tools/render.py full --force
python3 tools/render.py analysis --force
npm ci --prefix film
bash film/render.sh
```

The script streams frames to FFmpeg and writes `build/Diffraction.mp4` at 1920 × 1080, 60 fps. Move any previous video out of the way first.

## Audio channels

The first render produces the stereo soundtrack. The second records 16 channels from the same score. [activity.cjs](../film/activity.cjs) compares the last two channels with the soundtrack and stops if any sample differs by 0.000005 or more.

| Channel, zero based | Content |
| --- | --- |
| 0, 1 | The glass body plus strike and the vowel component before the lead high-pass filter |
| 2, 3 | Bass and kick |
| 4, 5, 6 | Snare, hats and wood |
| 7, 8 | Rising wash and pad |
| 9, 10, 11 | Left delay, right delay and combined room return |
| 12, 13 | Kick control envelope and gain applied to the pitched bus |
| 14, 15 | Final left and right audio |

The nine traces at the bottom of the frame show the previous two thirds of a second. Each uses its own scale. A point is the peak of 200 samples at 48 kHz. The newest point appears on the right.

## Timing

[score.cjs](../film/score.cjs) reads the melody and kick pattern. It offsets each cue by 56 ms for the 40 ms lead-in and 16 ms of limiter latency. [glyph.cjs](../film/glyph.cjs) packs the letters and math symbols into a texture.

In [art.metal](../film/art.metal), the glass and vowel signals drive the blue and amber ribbons. The kick expands a shell. Each delay channel controls a separate ring. The curves show relative changes in the signals. Use the traces to check individual attacks.

If you change the arrangement, update the beat positions and phrase fragments in `score.cjs`. Rerender both audio passes after editing a synth.

To check one frame after a build, run this in `film/`.

```sh
./film 17.9 | ffmpeg -v error -f rawvideo -pixel_format bgra -s 1920x1080 -i - -frames:v 1 frame.png
```
