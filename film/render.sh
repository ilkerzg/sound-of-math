#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
music=../build/full.wav
out=../build/Diffraction.mp4
if [ ! -f "$music" ] || [ ! -f ../build/analysis.wav ]; then
  echo "Run python3 tools/render.py full and python3 tools/render.py analysis from the repository root first." >&2
  exit 1
fi
if [ -e "$out" ]; then
  echo "Move $out before rendering again." >&2
  exit 1
fi
ffmpeg -v error -y -i "$music" -ac 1 -ar 48000 -f f32le track.f32
ffmpeg -v error -y -i "$music" -c:a pcm_f32le -f f32le stereo.f32
ffmpeg -v error -y -i ../build/analysis.wav -c:a pcm_f32le -f f32le taps.f32
node score.cjs
clang++ -std=c++17 -fobjc-arc -O3 -framework Foundation -framework Metal film.mm -o film
./film | ffmpeg -hide_banner -loglevel warning -n -f rawvideo -pixel_format bgra \
  -video_size 1920x1080 -framerate 60 -i - -i "$music" -map 0:v -map 1:a \
  -vf 'scale=out_color_matrix=bt709:out_range=tv:flags=accurate_rnd+full_chroma_int,format=yuv420p' \
  -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 \
  -preset fast -crf 16.5 -maxrate 32M -bufsize 48M -g 120 -threads 9 \
  -pix_fmt yuv420p -c:a aac -b:a 320k -ar 48000 -movflags +faststart \
  -metadata title="Diffraction | Sound of Math" "$out"
