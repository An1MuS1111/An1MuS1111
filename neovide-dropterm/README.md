# neovide-dropterm

`Ctrl+/` in Neovide slides an Alacritty popup up over it; `Ctrl+/` again hides it.
Each project gets its own tmux session, started in the project's git root (or
`LazyVim.root()` outside git) and named after that folder. Sessions keep running
when the popup is hidden or closed. KDE Plasma 6 on Wayland.

## Setup

Needs KDE Plasma 6 (Wayland), Alacritty, tmux, Neovide and Neovim. From the repo root:

    make link                       # nvim (has the keymap), alacritty, tmux
    ./neovide-dropterm/install.sh   # also run this to update

Then restart Neovide.

## Settings

- Size: `WIDTH`, `HEIGHT`, `MARGIN` in `kwin-script/contents/code/main.js`
- Animation time: `DURATION` in `kwin-effect/contents/code/main.js`
- Font, colours: inherited from your Alacritty config; popup-only overrides go in
  `alacritty/neovide-term.toml.in`

Run `./install.sh` after changing any of these.

The key is mapped in `~/.config/nvim/lua/config/keymaps.lua`, in the Neovide block.

## Uninstall

    kpackagetool6 -t KWin/Script -r neovide-term
    kpackagetool6 -t KWin/Effect -r neovide-term-slide
    rm ~/.local/bin/neovide-term ~/.config/alacritty/neovide-term.toml

Then remove the keymap, and the "Neovide terminal popup" rule in
System Settings > Window Management > Window Rules.
