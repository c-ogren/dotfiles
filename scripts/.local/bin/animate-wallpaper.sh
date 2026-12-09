#!/usr/bin/env bash
# Animate the static wallpaper for mpvpaper (desktop): mist drifting slowly
# through the valley and a salmon glow that breathes in the sky, as a seamless
# loop. The source stays the fallback: swaybg shows it under mpvpaper.
#
#   animate-wallpaper.sh [WIDTHxHEIGHT] [OUTPUT]
#
# Defaults: 3440x1440 (the desktop's ultrawide) and
# ~/wallpaper/wallpaper-animated.mp4. ~/wallpaper is a real directory, so the
# video stays out of git; only wallpaper.png is linked in from the repo.
set -euo pipefail

size=${1:-3440x1440}
out=${2:-$HOME/wallpaper/wallpaper-animated.mp4}
src=$HOME/wallpaper/wallpaper.png
W=${size%x*}
H=${size#*x}

fps=25           # divides the desktop's 50 Hz evenly, so motion doesn't judder
loop=40          # loop length in seconds
fade=8           # the mist's last $fade s cross-fade into its first, hiding the seam
crop_y=0.35      # which band of a 16:9 image survives a wider crop: 0 top, 1 bottom
mist_color=0xc9d1d9  # palette foreground
glow_color=0xff7b72  # palette salmon (same as the active border)

# Mist and glow masks are soft, so they're computed at quarter size and scaled up.
nw=$((W / 4))
nh=$((H / 4))
drift=3          # mist drift in quarter-size px/s (12 px/s at full size)
total=$((loop + fade))
gen_w=$((nw + drift * total + 2))
# Perlin scales are per frame, so widen xscale with the generated width to keep
# mist banks about 3x wider than tall on screen.
xscale=$(awk -v g="$gen_w" -v n="$nw" 'BEGIN { printf "%.4f", 1.6 * g / n }')

filter="
[0:v]scale=$W:$H:force_original_aspect_ratio=increase,crop=$W:$H:(iw-$W)/2:(ih-$H)*$crop_y,format=rgba,
 loop=loop=$((fps * loop - 1)):size=1:start=0,setpts=N/($fps*TB)[bg];

perlin=s=${gen_w}x$nh:r=$fps:octaves=4:persistence=0.5:xscale=$xscale:yscale=2.0:tscale=0.05:random_mode=seed:seed=7,
 trim=duration=$total,crop=$nw:$nh:x='t*$drift':y=0,format=gray,
 geq=lum='255*0.5*pow(clip((lum(X,Y)/255-0.45)/0.3,0,1),1.3)*exp(-pow((Y/H-0.6)/0.16,2))',
 split=3[m1][m2][m3];
[m1]trim=0:$fade,setpts=PTS-STARTPTS[head];
[m2]trim=$fade:$loop,setpts=PTS-STARTPTS[mid];
[m3]trim=$loop:$total,setpts=PTS-STARTPTS[tail];
[tail][head]blend=all_expr='A*(1-T/$fade)+B*(T/$fade)'[xf];
[xf][mid]concat=n=2:v=1:a=0,scale=$W:$H:flags=bicubic[mist_a];
color=c=$mist_color:s=${W}x$H:r=$fps:d=$loop,format=rgba[mist_c];
[mist_c][mist_a]alphamerge[mist];

nullsrc=s=${nw}x$nh:r=$fps:d=$loop,format=gray,
 geq=lum='255*(0.06+0.05*sin(2*PI*T/$loop))*pow(clip(1-Y/(H*0.42),0,1),1.6)',
 scale=$W:$H:flags=bicubic[glow_a];
color=c=$glow_color:s=${W}x$H:r=$fps:d=$loop,format=rgba[glow_c];
[glow_c][glow_a]alphamerge[glow];

[bg][glow]overlay=format=auto[lit];
[lit][mist]overlay=format=auto,format=yuv420p[out]
"

mkdir -p "$(dirname "$out")"
echo "Rendering ${W}x$H, ${loop}s at ${fps} fps -> $out"
ffmpeg -hide_banner -v error -stats -y \
	-framerate "$fps" -i "$src" \
	-filter_complex "$filter" -map '[out]' -t "$loop" \
	-c:v libx264 -preset medium -crf 20 -g $((fps * 2)) -movflags +faststart -an \
	"$out"
echo "Done: $out"
