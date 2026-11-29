#!/usr/bin/env bash
# «Сотворение» v2: полная песня (240 с), 9:16 1080x1920 25fps, рык льва под песней.
# Использование: montage_v2.sh <папка_с_клипами> <song.wav> <lion.mp3> <выход.mp4>
set -euo pipefail
C="$1"; SONG="$2"; LION="$3"; OUT="$4"
V="fps=25,scale=1080:1920,setsar=1"
CROP="crop=670:1190:205:0,scale=1080:1920,setsar=1"   # кусок 2, 4.8–9.2 с: врезка по пояс

ffmpeg -v error -y \
  -i "$C/m01b.mp4" -i "$C/m02.mp4" -i "$C/m03.mp4" -i "$C/m04v2.mp4" \
  -i "$C/m05v2.mp4" -i "$C/m06.mp4" -i "$C/m07.mp4" -i "$C/m08.mp4" \
  -i "$C/m09.mp4" -i "$C/m09b_lines.mp4" -i "$C/m10.mp4" -i "$C/m10d2.mp4" \
  -i "$C/m10e.mp4" -i "$C/m11.mp4" -i "$C/m12.mp4" -i "$C/m13.mp4" \
  -i "$C/m14a3.mp4" -i "$C/m14b2.mp4" \
  -i "$SONG" -i "$LION" \
  -filter_complex "
  [0:v]$V,trim=0:15,setpts=PTS-STARTPTS[v1];
  [1:v]$V,split=3[s2a][s2b][s2c];
  [s2a]trim=0:4.8,setpts=PTS-STARTPTS[v2a];
  [s2b]trim=4.8:9.2,setpts=PTS-STARTPTS,$CROP[v2b];
  [s2c]trim=9.2:15,setpts=PTS-STARTPTS[v2c];
  [2:v]$V,trim=0:15,setpts=PTS-STARTPTS[v3];
  [3:v]$V,trim=0:15,setpts=PTS-STARTPTS[v4];
  [4:v]$V,trim=0:15,setpts=PTS-STARTPTS[v5];
  [5:v]$V,trim=1.0:15,setpts=PTS-STARTPTS[v6];
  [6:v]$V,trim=0:15,setpts=PTS-STARTPTS[v7];
  [7:v]$V,trim=0:14.65,setpts=PTS-STARTPTS[v8];
  [8:v]$V,trim=0:8,setpts=PTS-STARTPTS[v9];
  [9:v]$V,trim=0:20,setpts=PTS-STARTPTS[v9b];
  [10:v]$V,trim=0:8.6,setpts=PTS-STARTPTS[v10a];
  [11:v]$V,trim=0.04:7.33,setpts=PTS-STARTPTS[v10d];
  [12:v]$V,trim=0:20.83,setpts=PTS-STARTPTS[v10e];
  [13:v]$V,trim=2:12,setpts=PTS-STARTPTS[v11];
  [14:v]$V,trim=0:11.96,setpts=PTS-STARTPTS[v12];
  [15:v]$V,trim=0:11,setpts=PTS-STARTPTS[v13];
  [16:v]$V,trim=0:12,setpts=PTS-STARTPTS[v14a];
  [17:v]$V,trim=0:11.67,setpts=PTS-STARTPTS,fade=t=out:st=9.17:d=2.5[v14b];
  [v1][v2a][v2b][v2c][v3][v4][v5][v6][v7][v8][v9][v9b][v10a][v10d][v10e][v11][v12][v13][v14a][v14b]concat=n=20:v=1:a=0[v];
  [18:a]atrim=0:240,asetpts=PTS-STARTPTS,volume=0.55:enable='between(t,99.4,100.9)'[song];
  [19:a]atrim=start=1.0,asetpts=PTS-STARTPTS,volume=4.5,adelay=99420|99420,apad[lion];
  [song][lion]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.95,afade=t=out:st=236:d=4[a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p \
  -c:a aac -b:a 256k -movflags +faststart -t 240 "$OUT"
ffprobe -v error -show_entries format=duration -of csv=p=0 "$OUT"
