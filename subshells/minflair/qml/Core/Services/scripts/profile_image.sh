#!/usr/bin/env bash
# Ryoku adapter for minflair's profile_image.py (Pillow is not shipped).
# `kind` asks for a file and prints {"uri","ratio"}; `kind uri` keeps a copy
# and its PNG still in quickshell/profile and prints the saved file's URI.
set -euo pipefail

kind=$1
case $kind in avatar) limit=768 ;; banner) limit=2560 ;; *) exit 2 ;; esac
folder=${XDG_DATA_HOME:-$HOME/.local/share}/quickshell/profile
mkdir -p "$folder"
staging=$(mktemp -d "$folder/.staging.XXXXXX")
trap 'rm -rf "$staging"' EXIT

uri() {
	jq -rn --arg p "$1" '"file://" + ($p | split("/") | map(@uri) | join("/"))'
}

is_movie() {
	[[ ${1,,} =~ \.(gif|mp4|webm)$ ]]
}

# First frame, scaled down, as PNG. Stills go in on stdin so ffmpeg reads the
# content, not a %d pattern in the name.
still() {
	local args=(-v error -y)
	if is_movie "$1"; then
		ffmpeg -nostdin "${args[@]}" -protocol_whitelist file -format_whitelist gif,mov,matroska,webm -i "file:$1" \
			-map 0:V:0 -frames:v 1 -vf "scale='min($limit,iw)':'min($limit,ih)':force_original_aspect_ratio=decrease" "$2"
	else
		ffmpeg "${args[@]}" -protocol_whitelist pipe -format_whitelist png_pipe,jpeg_pipe,webp_pipe -i pipe:0 \
			-frames:v 1 -vf "scale='min($limit,iw)':'min($limit,ih)':force_original_aspect_ratio=decrease" "$2" <"$1"
	fi
}

if [[ $# -eq 1 ]]; then
	status=0
	file=$(zenity --file-selection --title="Choose $kind" \
		--file-filter="Images and videos | *.gif *.GIF *.mp4 *.MP4 *.webm *.WEBM *.png *.jpg *.jpeg *.webp *.PNG *.JPG *.JPEG *.WEBP") || status=$?
	((status == 1)) && exit 0
	((status == 0)) || exit "$status"
	still "$file" "$staging/probe.png"
	size=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 "$staging/probe.png")
	jq -cn --arg uri "$(uri "$file")" --argjson w "${size%,*}" --argjson h "${size#*,}" '{uri: $uri, ratio: ($w / $h)}'
	exit 0
fi

[[ $2 == file:///* ]] || exit 2
encoded=${2#file://}
printf -v source '%b' "${encoded//%/\\x}"
poster=$folder/$kind.png
target=$poster
suffix=${source##*.}
suffix=${suffix,,}
is_movie "$source" && target=$folder/$kind.$suffix

still "$source" "$staging/$kind.png"
chmod 600 "$staging/$kind.png"
if [[ $target != "$poster" ]]; then
	cp -- "$source" "$staging/movie"
	chmod 600 "$staging/movie"
	mv -f "$staging/movie" "$target"
fi
mv -f "$staging/$kind.png" "$poster"
for ext in gif mp4 webm; do
	[[ $target == "$folder/$kind.$ext" ]] || rm -f "$folder/$kind.$ext"
done
stamp=$(stat -c %.9Y "$target")
printf '%s#%s\n' "$(uri "$target")" "${stamp/./}"
