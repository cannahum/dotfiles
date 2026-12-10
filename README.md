# Jon's environment files

Configs for an Omarchy (Arch + Hyprland) laptop, with parts that also work on macOS.
Each top-level directory is a [GNU Stow](https://www.gnu.org/software/stow/) package
mirroring `$HOME`.

## Set up a machine

```sh
git clone git@github.com:cannahum/dotfiles.git ~/dotfiles
~/dotfiles/bin/bootstrap                # core: zsh mise nvim kitty herdr (any machine, Mac included)
~/dotfiles/bin/bootstrap kanata rclone  # add optional modules by name
~/dotfiles/bin/bootstrap --all          # core + all optional
~/dotfiles/bin/bootstrap --list         # see which is which
```

Optional modules: `tmux kanata hyprland omarchy-shell rclone` (the last four are
Linux/Omarchy only). Each module links its package into `$HOME` and then does its
own setup (backing up any conflicting files first, installing hooks, enabling
services). They're safe to rerun.

### Prerequisites

- **bash 4.4 or newer**, on every machine. The bootstrap scripts need it. Linux has
  it already; **macOS ships bash 3.2**, so install a newer one (`brew install bash`)
  and make sure it comes first on `PATH` (`bash --version` should say 4.4+ or 5.x).
- **Homebrew, on macOS.** First-time setup, in a Terminal:

  ```sh
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"   # brew on PATH for this terminal (Intel Mac: /usr/local/bin/brew)
  brew install bash stow mise neovim starship git gh
  brew install --cask kitty 1password 1password-cli
  hash -r && bash --version                   # must say 4.4+ (5.x); if not, brew's bin isn't first on PATH
  ```

  Run `bin/bootstrap` from that same terminal, so it picks up Homebrew's bash.
  (`.zshrc` adds Homebrew to `PATH` itself in new shells once zsh is set up.)
- **GNU Stow.** `sudo pacman -S stow` / `brew install stow` / `sudo apt install stow`.
  Bootstrap stops with these instructions if it's missing.
- **1Password app + CLI**, with *Settings → Developer → Integrate with 1Password CLI*
  turned on. `.zshrc` loads API keys from the `Dotfiles` vault (references in
  `zsh/.config/zsh/secrets.tpl`), aerc reads the iCloud mail password from it, and
  the `rclone` module restores the Google Drive login (`rclone.conf` document) from it.
  Without it, shells still start, just without those secrets.

### No Stow?

`bin/bootstrap --copy` copies the files instead of linking them, with warnings.
Copies don't stay in sync: rerun it after pulling, and anything you edit in `$HOME`
has to be copied back into the repo by hand.

## Packages without a bootstrap module

Stow these by hand if you want them: `stow aerc gitconfig pipewire` (from `~/dotfiles`).

- `aerc`: also run `chmod 600 ~/dotfiles/aerc/.config/aerc/accounts.conf`;
  aerc refuses to start otherwise, and git doesn't keep that permission.
- `gitconfig`: add `[include] path = ~/.gitconfig_aliases` and
  `path = ~/.gitconfig_pull` and `path = ~/.gitconfig_init` to `~/.gitconfig`.
- `pipewire`: run `~/.config/pipewire/pipewire.conf.d/pw-profile default` once.

## Local-only files

`~/.zshrc_local` is sourced near the end of `.zshrc` (after the 1Password secrets,
so it can override them), for machine-specific settings that don't belong in git.

## Maintaining

### Add a secret (env var)

1. In 1Password, create an item in the `Dotfiles` vault: put the secret in the
   `credential` field and the variable name in `username` (that's the convention).
2. Add a line to `zsh/.config/zsh/secrets.tpl`:
   `export MY_VAR='{{ op://Dotfiles/<item title>/credential }}'`
3. `reload-zsh`. Only references go in git, never values.

### Add a bootstrap module

1. Create `bin/bootstrap-<name>` (copy `bin/bootstrap-kitty`, the simplest one).
   Source `bin/lib/stow.sh` and call `stow_package <name>` to place the files;
   don't call `stow` directly.
2. Add `<name>` to `CORE` or `OPTIONAL` in `bin/bootstrap`.

### How linking works

`bin/lib/stow.sh` is the only place that runs Stow (or copies, with `--copy`).
It applies the repo-root `.stow-local-ignore` to every package, which Stow
wouldn't do by itself (it only reads that file from inside a package directory).
