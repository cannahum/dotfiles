# Jon's environment files

Configs for an Omarchy (Arch + Hyprland) laptop, with parts that also work on macOS.
Each top-level directory is a [GNU Stow](https://www.gnu.org/software/stow/) package
mirroring `$HOME`.

## Set up a machine

```sh
git clone git@github.com:cannahum/dotfiles.git ~/dotfiles
~/dotfiles/bin/bootstrap                # core: zsh mise nvim kitty herdr gitconfig (any machine, Mac included)
~/dotfiles/bin/bootstrap kanata rclone  # add optional modules by name
~/dotfiles/bin/bootstrap --all          # core + all optional
~/dotfiles/bin/bootstrap --list         # see which is which
```

Optional modules: `tmux kanata hyprland omarchy-shell rclone` (the last four are
Linux/Omarchy only). Each module links its package into `$HOME` and then does its
own setup (backing up any conflicting files first, installing hooks, enabling
services). They're safe to rerun.

### Prerequisites

- **bash 3.2 or newer.** The bootstrap scripts stay compatible with the bash 3.2
  that macOS ships, so there's no need to upgrade it.
- **Homebrew, on macOS.** First-time setup, in a Terminal:

  ```sh
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"   # brew on PATH for this terminal (Intel Mac: /usr/local/bin/brew)
  brew install stow mise neovim starship git gh
  brew install --cask kitty 1password 1password-cli
  ```

  Run `bin/bootstrap` from that same terminal so Homebrew's tools are on `PATH`.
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

## Git

`bin/bootstrap gitconfig` (part of core) stows only the three universal snippets
(`.gitconfig_aliases`, `.gitconfig_pull`, `.gitconfig_init`) and adds an `include.path`
for each to your global git config, skipping any already there, so it's safe to rerun.
Your real `~/.gitconfig` is never stowed: identity (`user.name`, `user.email`),
credential helpers and work-only settings stay local to each machine. The module
prints a closing note with where the includes went and warns if the identity isn't set;
until you set `user.name` and `user.email` there, commits on that machine won't be attributed to you.

## Packages without a bootstrap module

Stow these by hand if you want them: `stow aerc pipewire` (from `~/dotfiles`).

- `aerc`: also run `chmod 600 ~/dotfiles/aerc/.config/aerc/accounts.conf`;
  aerc refuses to start otherwise, and git doesn't keep that permission.
- `pipewire`: run `~/.config/pipewire/pipewire.conf.d/pw-profile default` once.

## Workspaces across monitors (Omarchy 4.5+)

Omarchy gives each monitor its own block of ten workspaces (the laptop panel owns
1-10, the next monitor 11-20, and the bar relabels each block 1-10). There is no
toggle for the old global numbering. `hyprland/.config/hypr/bindings.lua` layers a
small override on top: `Super+1/4/5` go to the **external** monitor's slot and
`Super+2/3` to the **laptop** panel's slot (also `Super+Shift+N` to move a window
and `Super+Shift+Alt+N` to move it silently). The monitor is chosen when the key
is pressed (first non-internal output), so any dock works; with no external
monitor all five keys use the laptop. `Super+6..0` stay Omarchy's defaults. To
get stock behaviour back on a key, change the `for slot = 1, 5` range.

It uses only public Omarchy API (`o.rebind`, `o.workspaces.focus`,
`o.workspaces.workspace_id`), so after an Omarchy update, if the keys misbehave,
re-read `/usr/share/omarchy/default/hypr/monitor-workspaces.lua`.

**Known issue (upstream, not fixable here).** When the external monitor is
unplugged, Omarchy's `reconcile()` moves its workspaces into the laptop's block,
keeping each slot number when it is free and otherwise taking the next free one.
So with the laptop already using slot 1, the external's 1, 4, 5 can land on
4, 5, 6 (or 3). Replugging does not always put them back. This is Omarchy's
behaviour, not these bindings; overriding `reconcile()` would fight Omarchy on
every monitor change. It looks like
[omacom/omarchy#16328](https://github.com/omacom/omarchy/issues/16328)
(workspaces renumber to the next free slots after a monitor dropout instead of
returning to their original ones); related:
[#19564](https://github.com/omacom/omarchy/issues/19564),
[#17759](https://github.com/omacom/omarchy/issues/17759),
[#18719](https://github.com/omacom/omarchy/issues/18719).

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
