#!/usr/bin/env bash
#
# Patch fonts with Nerd Font icons using the official Nerd Fonts font-patcher,
# run inside a throwaway Docker container (no local fontforge needed).
#
# Usage:
#   scripts/patch-fonts.sh [-o OUTDIR] [--mono|--propo] FONT.ttf [FONT.ttf ...]
#
# Output files keep the input file names, so they can replace the originals
# in internal/fonts/ without touching the Go code or the themes.
#
# Options:
#   -o, --output DIR  Where to write the patched fonts (default: ./patched)
#   --mono            Single-width icons (use for monospaced fonts)
#   --propo           Variable-width icons (use for proportional fonts)
#
# If neither --mono nor --propo is given, fonts whose name contains "Mono"
# are patched as mono and all others as proportional.
#
# Environment:
#   NERD_FONTS_VERSION  Nerd Fonts release to use (default: v3.5.1)
#   NERD_FONTS_SETS     Glyph sets to add (default: everything fpdf can render;
#                       Material Design is left out because fpdf only reads
#                       Basic Multilingual Plane glyphs)
#   DOCKER_IMAGE        Image used to run the patcher (default: ubuntu:24.04)
#
# Always patch the ORIGINAL upstream fonts, never fonts that are already
# patched. Example (bundled Liberation fonts, from
# https://github.com/liberationfonts/liberation-fonts/releases):
#   scripts/patch-fonts.sh -o internal/fonts /path/to/liberation/Liberation*.ttf
#
# Note: the patcher renames the font family internally (OFL reserved font
# names). That is fine here, since fonts are registered by name in the Go code.

set -euo pipefail

VERSION="${NERD_FONTS_VERSION:-v3.5.1}"
SETS="${NERD_FONTS_SETS:---fontawesome --fontawesomeext --fontlogos --octicons --codicons --powersymbols --pomicons --powerline --powerlineextra --weather}"
IMAGE="${DOCKER_IMAGE:-ubuntu:24.04}"

out="patched"
mode="auto"
fonts=()

while [[ $# -gt 0 ]]; do
	case "$1" in
	-o | --output) out="$2"; shift 2 ;;
	--mono) mode="mono"; shift ;;
	--propo) mode="propo"; shift ;;
	-h | --help) sed -n '2,/^set -e/p' "$0" | sed '$d;s/^# \{0,1\}//'; exit 0 ;;
	-*) echo "unknown option: $1" >&2; exit 1 ;;
	*) fonts+=("$1"); shift ;;
	esac
done

if [[ ${#fonts[@]} -eq 0 ]]; then
	echo "no fonts given; see --help" >&2
	exit 1
fi

command -v docker >/dev/null || { echo "docker is required" >&2; exit 1; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/in" "$work/out" "$out"

curl -fsSL -o "$work/patcher.zip" \
	"https://github.com/ryanoasis/nerd-fonts/releases/download/${VERSION}/FontPatcher.zip"
unzip -q "$work/patcher.zip" -d "$work/patcher"

# Build a job list (input name + width mode); fonts are copied by basename.
jobs=""
for f in "${fonts[@]}"; do
	name="$(basename "$f")"
	cp "$f" "$work/in/$name"

	m="$mode"
	if [[ "$m" == "auto" ]]; then
		[[ "$name" == *Mono* ]] && m="mono" || m="propo"
	fi

	jobs+="$name $m"$'\n'
done

docker run --rm -e PYTHONDONTWRITEBYTECODE=1 -e SETS="$SETS" -e JOBS="$jobs" -v "$work:/w" -w /w "$IMAGE" bash -c '
set -euo pipefail
apt-get update -qq >/dev/null
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq fontforge python3-fontforge >/dev/null

while read -r name m; do
	[[ -z "$name" ]] && continue
	flag="--variable-width-glyphs"
	[[ "$m" == "mono" ]] && flag="--mono"

	rm -rf tmp && mkdir tmp
	python3 patcher/font-patcher -q $flag $SETS -out tmp "in/$name" >/dev/null

	# The patcher picks a long output name; keep the original one.
	mv tmp/* "out/$name"
	echo "patched $name ($m)"
done <<< "$JOBS"

chown -R '"$(id -u):$(id -g)"' /w
'

cp "$work"/out/* "$out/"
echo "done: $out"
