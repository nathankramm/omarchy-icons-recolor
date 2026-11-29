# omarchy-icons-recolor

Omarchy draws its own apps' icons in the theme's colors. Every other app keeps
its own full-color icon: the web apps you add with `omarchy webapp install`,
and most packaged apps. In the dock, the app grid and the launcher they stand
out.

`omarchy-icons-recolor` recolors those icons. It takes the icon the launcher
already shows for each app and maps every pixel's lightness onto three of the
theme's icon colors: the contrast color for the darkest parts, the main color
for the middle, the paper for the lightest. A logo with nothing light in it,
like a black glyph, is read the other way round, so it doesn't disappear into
a dark theme's background (and a light one into a light theme's). The result is
fitted to the size the icon set draws at.

A plain square backdrop behind a logo, like a favicon's or an iOS icon's, is
taken away, the way the set draws logos without one. A backdrop that isn't
plain, like a gradient, stays as a tile with its corners rounded.

It covers every app the launcher shows:

- an icon name: the file the shell finds for it, in any icon theme context;
- an icon the app doesn't ship: the stand-in the shell shows for it, recolored;
- an icon given as a file path (older web apps, AppImages): that file;
- no icon at all: the stand-in.

Apps the launcher hides are left alone, and so is any icon the icon set draws.
A set that draws nothing, like `original`, means every app keeps its own icon.

## Proposed for Omarchy

`omarchy.patch` adds it to Omarchy in three places:

1. `bin/omarchy-icons-recolor`, the command.
2. One call in `bin/omarchy-theme-set-icons`, right after the set is drawn, so
   the recolored icons go through the same rename, linking, cleanup and
   `icons.revision` as the set's own drawings, on every theme switch.
3. `shell/services/AppLibrary.qml`: an entry that gives its icon as a file
   path, or none at all, finds its recolored copy; and when the launcher's apps
   change (an app installed or removed between theme switches), the shell runs
   the command once things settle, so a new app is recolored as it appears.

## Try it on Omarchy 4 (edge or dev)

```bash
tests/test.sh                                   # in a throwaway home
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

Needs ImageMagick and `rsvg-convert`. MIT licensed.
