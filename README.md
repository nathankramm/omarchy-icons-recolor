# omarchy-icons-recolor

Omarchy 4 draws its own apps' icons in the theme's colors. Every other app
keeps its own full-color icon: the web apps you add with
`omarchy webapp install`, and most packaged apps. In the dock, the app grid and
the launcher, they stand out.

`omarchy-icons-recolor` recolors those icons in the current theme's colors,
and does it again on every theme switch.

![Icons the set draws, then eight web apps: first in their own colors, then recolored](docs/before-after.png)

*Rendered from the icon files on an Omarchy 4 laptop (papercraft icon set).
The first four icons are the set's own drawings; the other eight are web apps.*

## How it works

It takes the icon the launcher already shows for each app and draws it the way
the icon set draws logos: flat, in the set's colors. The logo's tones are read
from its lightness, up to three, a gradient counting as one.

- The tone that covers most of the logo is its body, in the set's main gradient
  (`icon_main` to `icon_main_end`), whatever its own color.
- A part on the logo's outline (Slack's pieces, Proxmox's second X) takes the
  color halfway between the main color and the paper.
- Inside the logo, light and dark keep their order: of two details (a page and
  the lines on it) the lighter takes `icon_paper`, as the set's cut-outs do, and
  the darker `icon_contrast`. A lone detail takes `icon_paper` where that reads
  on the main color (a contrast of 3, as for large text), else whichever of the
  two reads better, which on most dark themes is the dark one.
- A drawing that is all texture, like an engraving, keeps its shading, from
  `icon_contrast` through the main color to `icon_paper`.

Under a set that gives its drawings a hard shadow (papercraft) the logo gets the
same one; under one that doesn't (arcade), none. The result is fitted to the
size the icon set draws at.

A plain square backdrop behind a logo, like a favicon's or an iOS icon's, is
taken away, the way the set draws logos without one. A backdrop that isn't
plain, like a gradient, stays as a tile with its corners rounded.

Nothing is drawn by hand, so it covers every app the launcher shows, including
ones installed later:

- an icon name: the file the shell finds for it, in any icon theme context;
- an icon given as a file path (older web apps, AppImages): that file;
- an icon the app doesn't ship, or none at all: the stand-in the shell shows,
  recolored, unless the set draws its own stand-in.

Apps the launcher hides are left alone, and so is any icon the icon set draws.
A set that draws nothing, like `original`, means every app keeps its own icon.

## Proposed for Omarchy

Proposed in [omacom/omarchy#20714](https://github.com/omacom/omarchy/pull/20714).

`omarchy.patch` adds it to Omarchy itself, in three places:

1. `bin/omarchy-icons-recolor`, the command.
2. One call in `bin/omarchy-theme-set-icons`, right after the set is drawn, so
   the recolored icons go through the same rename, linking, cleanup and
   `icons.revision` as the set's own drawings, on every theme switch.
3. `shell/services/AppLibrary.qml`: an entry that gives its icon as a file
   path finds its recolored copy; and when the launcher's apps change (an app
   installed or removed between theme switches), the shell runs the command
   once things settle, so a new app is recolored as it appears.

It applies to Omarchy's `quattro` branch at commit `28984239`, and Omarchy's
own CLI tests pass with it. It adds no packages: ImageMagick is already in
Omarchy, and `rsvg-convert` is already used by `omarchy-icons-preview`.

## Try it

Needs Omarchy 4 (icon sets arrived with it; Omarchy 3 has none to match).

```bash
git clone https://github.com/nathankramm/omarchy-icons-recolor ~/Projects/omarchy-icons-recolor
cd ~/Projects/omarchy-icons-recolor
tests/test.sh                                   # in a throwaway home; expect 40 passed
ln -sfn "$PWD/bin/omarchy-icons-recolor" ~/.local/bin/omarchy-icons-recolor
omarchy-icons-recolor                           # recolor now
```

Until Omarchy calls it itself, a theme switch puts the original icons back,
and a newly installed app keeps its own until the next run. To recolor after
every switch, add a hook:

```bash
mkdir -p ~/.config/omarchy/hooks/theme-set.d
printf '#!/bin/bash\n%s\n' "$HOME/.local/bin/omarchy-icons-recolor" >~/.config/omarchy/hooks/theme-set.d/50-icons-recolor
chmod +x ~/.config/omarchy/hooks/theme-set.d/50-icons-recolor
```

To go back, delete the hook and run `omarchy-theme-set-icons`: it removes
every icon the set didn't draw.

## Tests

`tests/test.sh` runs against the Omarchy at `$OMARCHY_PATH`
(`/usr/share/omarchy` by default) in a temporary home, so it never touches
your own icons. It covers each kind of icon above, hidden apps, backdrops,
theme switches, installs and removals, CRLF desktop entries, icon names that
try to leave the icons dir, names with `--`, theme modes, a run that waits on
a theme switch, picking the same drawing the shell shows when several themes
have one, and the patched `omarchy-theme-set-icons`.

MIT licensed.
