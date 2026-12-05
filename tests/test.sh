#!/bin/bash
# Tests omarchy-icons-recolor in a throwaway home against an Omarchy checkout:
#   OMARCHY_PATH=~/src/omarchy tests/test.sh
# Needs the checkout's bin (omarchy-icons-current, omarchy-theme-color, ...),
# ImageMagick's magick, and rsvg-convert. Never touches your real home.

set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
: "${OMARCHY_PATH:=/usr/share/omarchy}"
[[ -x $OMARCHY_PATH/bin/omarchy-theme-set-icons ]] || { echo "needs an Omarchy with icon sets at \$OMARCHY_PATH"; exit 1; }
REAL_PATH=$PATH
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
export HOME=$T XDG_DATA_HOME= XDG_CONFIG_HOME= XDG_CACHE_HOME= XDG_DATA_DIRS=$T/sys XDG_CURRENT_DESKTOP=Hyprland
export PATH=$ROOT/bin:$OMARCHY_PATH/bin:$REAL_PATH
C=$T/.local/state/omarchy/current I=$C/icons L=$T/.local/share/icons/hicolor/scalable/apps
A=$T/.local/share/applications S=$T/sys/applications W=$T/.local/share/icons/hicolor/256x256/apps
mkdir -p "$C/theme" "$A" "$S" "$W" "$T/sys/icons/hicolor/scalable/apps"
cp "$OMARCHY_PATH/themes/tokyo-night/colors.toml" "$C/theme/"

pass=0 fail=0
ok() { if eval "$2"; then echo "  ok   $1"; pass=$((pass + 1)); else echo "  FAIL $1"; fail=$((fail + 1)); fi; }
entry() { printf '[Desktop Entry]\nName=%s\nExec=%s\nType=Application\nIcon=%s\n%s' "$2" "$2" "$3" "${4:-}" >"$1/$2.desktop"; }
digest() { sha1sum <"$1" | cut -c1-12; }

# A web app's saved icon (red disc with a white center), a packaged app's SVG
# (a blue tile with a white glyph), a black logo, an app Omarchy draws, and
# entries the launcher hides.
magick -size 256x256 xc:none -fill '#e53935' -draw 'circle 128,128 128,24' -fill white -draw 'circle 128,128 128,84' "$W/mail.png"
entry "$A" Mail mail
printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect x="2" y="2" width="20" height="20" rx="4" fill="#1565c0"/><path d="M7 7h10v3H7zM7 12h10v5H7z" fill="#fff"/></svg>' >"$T/sys/icons/hicolor/scalable/apps/tool.svg"
entry "$S" tool tool
printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path d="M3 3h18L3 21z" fill="#000"/></svg>' >"$T/sys/icons/hicolor/scalable/apps/inky.svg"
entry "$S" inky inky
entry "$S" yt youtube
magick -size 64x64 xc:'#ff9800' "$W/hidden.png"; entry "$S" hidden hidden
printf '[Desktop Entry]\nType=Application\nName=hidden\nNoDisplay=true\n' >"$A/hidden.desktop"
magick -size 64x64 xc:'#ff9800' "$W/nodisplay.png"; entry "$S" nodisplay nodisplay 'NoDisplay=true\n'
magick -size 64x64 xc:'#ff9800' "$W/cmake-gui.png"; entry "$S" cmake-gui cmake-gui
magick -size 64x64 xc:'#ff9800' "$W/gnome.png"; entry "$S" gnome gnome 'OnlyShowIn=GNOME;\n'

# Apps a name can't cover: an icon given as a file path (web apps made before
# Omarchy 4, AppImages), no icon at all, a name no icon theme has, and a name
# only found outside the app contexts.
magick -size 256x256 xc:none -fill '#2e7d32' -draw 'polygon 128,16 240,240 16,240' "$A/old-webapp.png"
entry "$A" OldWeb "$A/old-webapp.png"
printf '[Desktop Entry]\nName=Bare\nExec=bare\nType=Application\n' >"$S/bare.desktop"
entry "$S" ghost no-such-icon
mkdir -p "$T/sys/icons/Adwaita/48x48/mimetypes" "$T/sys/icons/Adwaita/scalable/places"
magick -size 48x48 xc:none -fill '#455a64' -draw 'roundrectangle 6,10 42,38 4,4' -fill '#eceff1' -draw 'rectangle 10,16 38,34' \
  "$T/sys/icons/Adwaita/48x48/mimetypes/application-x-executable.png"
printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16"><path d="M1 3h5l2 2h7v9H1z" fill="#c62828"/></svg>' >"$T/sys/icons/Adwaita/scalable/places/folder-music.svg"
entry "$S" music folder-music
# A hidden folder in an icon dir is no icon theme: nothing in it is ever used.
# The same icon in an unrelated theme, bigger, and in hicolor: the shell shows
# hicolor's. And an icon whose name has "--" in it.
mkdir -p "$T/sys/icons/Decoy/512x512/apps" "$T/sys/icons/hicolor/256x256/apps"
magick -size 512x512 xc:'#c62828' "$T/sys/icons/Decoy/512x512/apps/ranked.png"
magick -size 256x256 xc:none -fill '#2e7d32' -draw 'circle 128,128 128,16' "$T/sys/icons/hicolor/256x256/apps/ranked.png"
entry "$A" Ranked ranked
cp "$T/sys/icons/hicolor/scalable/apps/tool.svg" "$T/sys/icons/hicolor/scalable/apps/dash--app.svg"
entry "$A" Dash dash--app
mkdir -p "$T/.local/share/icons/.stash"
magick -size 64x64 xc:'#ff00ff' "$T/.local/share/icons/.stash/no-such-icon.png"

# Web app icons on the platform's square: a plain one (GitHub's black cat on
# white) and a gradient one.
magick -size 180x180 xc:white -fill black -draw 'circle 90,90 90,40' "$W/plainsq.png"
entry "$A" PlainSq plainsq
magick -size 180x180 gradient:'#ff5f6d'-'#5f2c82' -fill white -draw 'circle 90,90 90,60' "$W/gradsq.png"
entry "$A" GradSq gradsq
# A favicon: no alpha channel, a plain backdrop, and a trunk in the backdrop's
# color that runs from the edge of the logo into it.
magick -size 180x180 xc:'#18bcf2' -fill '#f2f4f9' -draw 'polygon 90,40 140,80 140,140 40,140 40,80' \
  -fill '#18bcf2' -draw 'rectangle 86,90 94,140' -type TrueColor "PNG24:$W/house.png"
entry "$A" House house
alpha_at() { rsvg-convert -w 512 -h 512 "$1" -o "$T/a.png" && magick "$T/a.png" -format "%[fx:int(255*p{$2}.a)]" info:; }
# whether the drawn icon at x,y is opaque and within $4 (RGB distance) of color $3
near() {
  local c
  rsvg-convert -w 512 -h 512 "$1" -o "$T/c.png" || return 1
  c=$(magick "$T/c.png" -format "%[fx:int(255*p{$2}.r+0.5)] %[fx:int(255*p{$2}.g+0.5)] %[fx:int(255*p{$2}.b+0.5)] %[fx:int(255*p{$2}.a+0.5)]" info:)
  awk -v c="$c" -v h="$3" -v t="$4" 'function x(s, i) { return index("0123456789abcdef", tolower(substr(s, i, 1))) - 1 }
    BEGIN { split(c, v, " "); d = sqrt((v[1] - 16 * x(h, 2) - x(h, 3)) ^ 2 + (v[2] - 16 * x(h, 4) - x(h, 5)) ^ 2 + (v[3] - 16 * x(h, 6) - x(h, 7)) ^ 2)
      exit !(v[4] > 200 && d <= t) }'
}
# a role of the icon palette, as omarchy-icons-recolor reads it, for a colors.toml
palette() {
  { omarchy-theme-color --file "$1" --all; omarchy-theme-color --file "$1" --raw | sed 's/^/raw_/'; } |
    omarchy-theme-icon-palette | awk -F'\t' -v k="$2" '$1 == k { print $2 }'
}
tokyo=$OMARCHY_PATH/themes/tokyo-night/colors.toml latte=$OMARCHY_PATH/themes/catppuccin-latte/colors.toml
# The set's ways of drawing a logo's parts: a page with dark lines on a tile
# (two details inside the body), a shape whose lighter part runs along its
# outline, and an engraving (all texture).
magick -size 256x256 xc:none -fill '#2e7d32' -draw 'roundrectangle 8,8 248,248 40,40' -fill '#f5ecd7' \
  -draw 'rectangle 64,48 192,208' -fill '#111111' -draw 'rectangle 84,80 172,96' -draw 'rectangle 84,120 172,136' "$W/doc.png"
entry "$A" Doc doc
magick -size 256x256 xc:none -fill '#d32f2f' -draw 'circle 128,128 128,16' -fill black -draw 'circle 100,110 100,100' \
  -draw 'circle 156,110 156,100' "$W/critter.png"
entry "$A" Critter critter
magick -size 96x96 xc: -seed 7 +noise Random -colorspace gray -scale 256x256 \( +clone -fill black -colorize 100 -fill white \
  -draw 'circle 128,128 128,8' \) -alpha off -compose copy-opacity -composite "PNG32:$W/etching.png"
entry "$A" Etching etching
magick -size 200x120 xc:'#263238' -fill '#eceff1' -draw 'rectangle 120,0 199,119' "$W/halves.png"
entry "$A" Halves halves

echo "On its own (a theme-set hook):"
omarchy-theme-set-icons >/dev/null 2>&1
omarchy-icons-recolor
ok "a web app's icon is recolored, linked where the shell looks" '[[ -f $I/mail.svg && $(readlink "$L/mail.svg") == "$I/mail.svg" ]]'
ok "a packaged app's SVG icon too" '[[ -f $I/tool.svg ]] && grep -q "recolored from $T/sys/icons/hicolor/scalable/apps/tool.svg" "$I/tool.svg"'
ok "the icon carries the image, and renders" 'grep -q "data:image/png;base64," "$I/mail.svg" && rsvg-convert -w 32 "$I/mail.svg" -o "$T/r.png"'
ok "the shell is told: icons.revision moved" '[[ -s $C/icons.revision ]]'
ok "an icon the set draws is left to the set" '! grep -q omarchy-icons-recolor "$I/youtube.svg"'
ok "apps the launcher hides are left alone" '[[ ! -e $I/hidden.svg && ! -e $I/nodisplay.svg && ! -e $I/cmake-gui.svg && ! -e $I/gnome.svg ]]'
ok "a logo is drawn flat in the set's main color, whatever its own (a black one too)" \
  'near "$I/inky.svg" 170,200 "$(palette "$tokyo" icon_main)" 40'
ok "of two details inside it, the lighter takes icon_paper and the darker icon_contrast" \
  'near "$I/doc.svg" 255,221 "$(palette "$tokyo" icon_paper)" 30 && near "$I/doc.svg" 255,188 "$(palette "$tokyo" icon_contrast)" 30'
ok "a lone detail takes icon_contrast where icon_paper barely reads on the main color" \
  'near "$I/mail.svg" 256,256 "$(palette "$tokyo" icon_contrast)" 30'
ok "a small detail, like a pair of eyes, is kept" \
  'near "$I/critter.svg" 205,223 "$(palette "$tokyo" icon_contrast)" 30'
ok "an engraving keeps its shading, in the theme's colors" \
  'rsvg-convert -w 512 -h 512 "$I/etching.svg" -o "$T/e.png" &&
    magick "$T/e.png" -crop 100x100+206+206 -alpha off -colorspace gray -format "%[fx:standard_deviation]" info: |
    awk "{ exit !(\$1 > 0.08) }"'
tint=$(awk -v a="$(palette "$tokyo" icon_main)" -v b="$(palette "$tokyo" icon_paper)" 'function h(s, i) { return index("0123456789abcdef", tolower(substr(s, i, 1))) - 1 }
  function c(s, i) { return 16 * h(s, i) + h(s, i + 1) }
  BEGIN { printf "#%02x%02x%02x\n", (c(a, 2) + c(b, 2)) / 2 + 0.5, (c(a, 4) + c(b, 4)) / 2 + 0.5, (c(a, 6) + c(b, 6)) / 2 + 0.5 }')
ok "a part on the outline takes the color halfway between the main color and the paper" \
  'near "$I/halves.svg" 400,256 "$tint" 25'
ok "the set's hard shadow sits under it, where the set draws one" \
  'near "$I/mail.svg" 256,463 "$(palette "$tokyo" icon_shadow)" 30'
printf 'arcade\n' >"$C/icons.name"
omarchy-icons-recolor
ok "and not under a set that draws none (arcade)" '(( $(alpha_at "$I/mail.svg" 256,463) == 0 ))'
rm -f "$C/icons.name"
omarchy-icons-recolor
key="path-$(printf '%s' "$A/old-webapp.png" | md5sum | cut -c1-32)"
ok "an icon given as a file path is recolored under path-<md5 of the path>" \
  '[[ -f $I/$key.svg && -L $L/$key.svg ]] && grep -q "recolored from $A/old-webapp.png" "$I/$key.svg"'
if compgen -G "$OMARCHY_PATH/icons/$(omarchy-icons-current --id)/application-x-executable.svg*" >/dev/null; then
  ok "an entry with no icon gets the stand-in the set draws" \
    '[[ -f $I/application-x-executable.svg ]] && ! grep -q omarchy-icons-recolor "$I/application-x-executable.svg"'
  ok "so does a name no icon theme has: nothing is written under it (nor copied from a hidden folder)" '[[ ! -e $I/no-such-icon.svg ]]'
else
  ok "an entry with no icon: the stand-in is recolored under its own name" \
    'grep -q "recolored from $T/sys/icons/Adwaita/48x48/mimetypes/application-x-executable.png" "$I/application-x-executable.svg"'
  ok "a name no icon theme has: the stand-in, under that name (never a copy in a hidden folder)" \
    'grep -q "recolored from $T/sys/icons/Adwaita/48x48/mimetypes/application-x-executable.png" "$I/no-such-icon.svg"'
fi
ok "a name found only outside the app contexts is recolored from there" \
  'grep -q "recolored from $T/sys/icons/Adwaita/scalable/places/folder-music.svg" "$I/folder-music.svg"'
ok "the drawing recolored is the one the shell shows: hicolor's, not a bigger one in another theme" \
  'grep -q "recolored from $T/sys/icons/hicolor/256x256/apps/ranked.png" "$I/ranked.svg"'
ok "an icon named with \"--\" still makes a well-formed SVG" \
  'python3 -c "import sys, xml.dom.minidom; xml.dom.minidom.parse(sys.argv[1])" "$I/dash--app.svg"'
ok "the shell change applies to this Omarchy" \
  'patch --dry-run -s -d "$OMARCHY_PATH" -p1 <"$ROOT/AppLibrary.patch" >/dev/null'
ok "a plain square backdrop goes, as the set draws logos without one" \
  '(( $(alpha_at "$I/plainsq.svg" 75,75) == 0 && $(alpha_at "$I/plainsq.svg" 256,250) > 200 ))'
ok "a favicon's plain backdrop goes, and so does its color inside the logo" \
  '(( $(alpha_at "$I/house.svg" 75,75) == 0 && $(alpha_at "$I/house.svg" 114,376) > 200 && $(alpha_at "$I/house.svg" 255,376) == 0 ))'
ok "a gradient square stays as a tile, its corners rounded" \
  '(( $(alpha_at "$I/gradsq.svg" 58,58) == 0 && $(alpha_at "$I/gradsq.svg" 75,75) > 200 && $(alpha_at "$I/gradsq.svg" 256,60) > 200 && $(alpha_at "$I/gradsq.svg" 120,250) > 200 ))'
before=$(digest "$I/mail.svg")
omarchy-icons-recolor
ok "a second run recolors the app's own icon again, never its own output" \
  'grep -q "recolored from $W/mail.png" "$I/mail.svg" && [[ $(digest "$I/mail.svg") == "$before" ]]'
rev=$(cat "$C/icons.revision")
omarchy-icons-recolor
ok "a run with nothing new leaves the shell alone (icons.revision unchanged)" '[[ $(cat "$C/icons.revision") == "$rev" ]]'
magick -size 128x128 xc:none -fill '#6a1b9a' -draw 'rectangle 20,20 108,108' "$W/fresh.png"
entry "$A" Fresh fresh
omarchy-icons-recolor
ok "a newly installed app is recolored on the next run" '[[ -f $I/fresh.svg && -L $L/fresh.svg ]]'
rm "$A/Fresh.desktop"
omarchy-icons-recolor
ok "an app that's gone takes its recolored icon and link with it" '[[ ! -e $I/fresh.svg && ! -e $L/fresh.svg && -f $I/mail.svg ]]'
# The web app reinstalled with a new image under the same name, then put back.
rev=$(cat "$C/icons.revision")
cp "$W/mail.png" "$T/mail.orig.png"
magick -size 256x256 xc:none -fill '#43a047' -draw 'rectangle 40,40 216,216' "$W/mail.png"
omarchy-icons-recolor
ok "an app reinstalled with a new image is recolored from it, and the shell told" \
  '[[ $(digest "$I/mail.svg") != "$before" && $(cat "$C/icons.revision") != "$rev" ]]'
cp "$T/mail.orig.png" "$W/mail.png"
omarchy-icons-recolor

cp "$OMARCHY_PATH/themes/catppuccin-latte/colors.toml" "$C/theme/"
omarchy-theme-set-icons >/dev/null 2>&1
omarchy-icons-recolor
ok "a theme switch recolors in the new theme's colors" '[[ -f $I/mail.svg && $(digest "$I/mail.svg") != "$before" ]]'
ok "and in the new theme's main color" 'near "$I/inky.svg" 170,200 "$(palette "$latte" icon_main)" 40'
ok "a lone detail takes icon_paper where it reads on the main color" \
  'near "$I/mail.svg" 256,256 "$(palette "$latte" icon_paper)" 30'

echo "Edge cases:"
# An entry saved with CRLF line endings, and one whose icon "name" climbs out of
# the icons dir.
printf '[Desktop Entry]\r\nName=Crlf\r\nExec=crlf\r\nType=Application\r\nIcon=crlf\r\n' >"$A/Crlf.desktop"
magick -size 128x128 xc:none -fill '#00897b' -draw 'circle 64,64 64,8' "$W/crlf.png"
escape="recolor-escape-$$"
entry "$A" Escape "../../../../../../../../../../tmp/$escape"
omarchy-icons-recolor
ok "an entry saved with CRLF line endings is still read" '[[ -f $I/crlf.svg ]]'
ok "an icon name with a slash writes nothing outside the icons dir" \
  '[[ ! -e /tmp/$escape.svg ]] && [[ -z $(find "$T" -name "$escape.svg") ]]'
rm -f "$A/Crlf.desktop" "$A/Escape.desktop" "/tmp/$escape.svg"
# A theme whose background is written another way than #rrggbb.
sed 's/^background = .*/background = "rgb(26,27,38)"/' "$OMARCHY_PATH/themes/tokyo-night/colors.toml" >"$C/theme/colors.toml"
omarchy-icons-recolor
ok "a theme whose colors are written as rgb() still gives the set's colors" \
  'near "$I/inky.svg" 170,200 "$(palette "$C/theme/colors.toml" icon_main)" 40'
# A run that has to wait for a theme switch recolors for the theme it lands on.
cp "$OMARCHY_PATH/themes/tokyo-night/colors.toml" "$C/theme/"
omarchy-icons-recolor
(exec 9>"$C/.icons.lock"; flock 9; sleep 3) &
holder=$!
sleep 0.5
omarchy-icons-recolor &
runner=$!
sleep 0.5
cp "$OMARCHY_PATH/themes/catppuccin-latte/colors.toml" "$C/theme/"
wait "$holder" "$runner"
ok "a run waiting on a theme switch recolors in the colors the switch left" \
  'near "$I/inky.svg" 170,200 "$(palette "$latte" icon_main)" 40'

echo "Inside omarchy-theme-set-icons (the change proposed to Omarchy):"
mkdir -p "$T/patched"
sed 's|^omarchy-theme-set-templates --icons "\$THEME" "\$scratch/out" "\$scratch/set"$|&\n\n# Apps the set has no drawing for get their own icon recolored in the theme'"'"'s colors.\nomarchy-icons-recolor "$scratch/out"|' \
  "$OMARCHY_PATH/bin/omarchy-theme-set-icons" >"$T/patched/omarchy-theme-set-icons"
chmod +x "$T/patched/omarchy-theme-set-icons"
ok "the patch is one call, after the set is drawn" '[[ $(diff "$OMARCHY_PATH/bin/omarchy-theme-set-icons" "$T/patched/omarchy-theme-set-icons" | grep -c "^>") == 3 ]]'
cp "$OMARCHY_PATH/themes/tokyo-night/colors.toml" "$C/theme/"
PATH=$T/patched:$PATH omarchy-theme-set-icons
ok "one theme switch draws the set and recolors the rest, together" \
  '[[ -f $I/mail.svg && -f $I/tool.svg && $(readlink "$L/tool.svg") == "$I/tool.svg" ]] && grep -q "<path" "$I/youtube.svg"'
PATH=$T/patched:$PATH omarchy-theme-set-icons
ok "and they stay through the next switch" '[[ -f $I/mail.svg && -L $L/mail.svg ]]'
mkdir -p "$T/.config/omarchy"
PATH=$T/patched:$PATH omarchy-icons-set original >/dev/null 2>&1 || echo original >"$C/icons.name"
PATH=$T/patched:$PATH omarchy-theme-set-icons
ok "under the 'original' set every app keeps its own icon" '[[ ! -e $I/mail.svg && ! -e $L/mail.svg ]]'

echo "$pass passed, $fail failed"
exit $((fail > 0))
