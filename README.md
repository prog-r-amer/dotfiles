# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/) (previously [GNU Stow](https://www.gnu.org/software/stow/)).

## Layout

This repo is a chezmoi source directory. Each package's `.config/<app>` tree
was flattened into `dot_config/<app>`, matching chezmoi's `dot_` naming
convention for `~/.config/<app>`.

```
dot_config/
  dunst/
  eww/
  fish/
  foot/
  niri/
  nvim/
  starship.toml
  tmux/
  user-dirs.dirs
  zellij/
```

`.chezmoiignore` excludes generated files that shouldn't be managed (e.g.
`nvim`'s compiled packer file).

## Install chezmoi

```sh
sh -c "$(curl -fsLS get.chezmoi.io)"
```

or via your package manager / `nix-env -iA nixpkgs.chezmoi`.

## Bootstrap on a new machine

```sh
chezmoi init --apply --source ~/dotfiles https://github.com/<you>/dotfiles.git
```

If you already have this repo cloned to `~/dotfiles`:

```sh
chezmoi init --apply --source ~/dotfiles
```

This tells chezmoi to treat `~/dotfiles` as its source directory (instead of
the default `~/.local/share/chezmoi`) and applies the configs to your home
directory.

## Everyday usage

```sh
chezmoi edit ~/.config/fish/config.fish   # edit via chezmoi (opens source file)
chezmoi diff                              # preview changes before applying
chezmoi apply                             # apply source state to home dir
chezmoi cd                                # cd into the source directory (this repo)
```

After editing files directly in this repo, run `chezmoi apply` to sync them
into `~/.config/...`.

## Migrating away from the old Stow setup

The previous `*_stow.sh` helper scripts and per-package top-level directories
(`dunst/`, `eww/`, `fish/`, ...) have been removed. If you still have stow
symlinks in your home directory from the old setup, unstow first so chezmoi
can manage plain files/directories instead:

```sh
cd ~/dotfiles
stow -D dunst eww fish foot niri-desktop nvim starship tmux user-dirs zellij
```

Then run `chezmoi init --apply --source ~/dotfiles` as above.
