# .dotfiles

My own Arch Linux Hyprland dotfiles maintained via GNU stow.

## Necessary Packages

The package lists live in `packages/pacman.txt` and `packages/aur.txt`. The AUR list needs [yay](https://github.com/Jguer/yay#installation).

```bash
grep -vE '^\s*(#|$)' packages/pacman.txt | sudo pacman -S --needed -
yay -S --needed $(grep -vE '^\s*(#|$)' packages/aur.txt)
```

[arch-installation-script](https://github.com/TarikEren/arch-installation-script) installs both lists and these dotfiles on a new system.

## Installation

```bash
./install.sh
```

Existing configs are moved to `~/.dotfiles-backup/<timestamp>` before linking.
