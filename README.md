# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/) and a Homebrew `Brewfile`.

```sh
make            # list every target
make bootstrap  # install Brewfile packages, then symlink everything into ~
```

Each top-level directory (`nvim`, `zsh`, `tmux`, …) is a stow package, so a
single one can be linked or unlinked on its own:

```sh
make stow-nvim
make restow-nvim
make unstow-nvim
make simulate     # dry run of the full stow
```

Homebrew: `make brew`, `make brew-check`, `make brew-dump`, `make brew-upgrade`.

Override the link destination with `TARGET=`, and add `V=1` for verbose stow output.
