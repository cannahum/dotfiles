# shellcheck shell=bash
# Shared by bin/bootstrap and bin/bootstrap-*: put a package's files into $HOME,
# either linked with GNU Stow (the normal way) or, on a machine without Stow,
# copied (DOTFILES_COPY=1 / `bin/bootstrap --copy`), with loud warnings that
# copies don't stay in sync with the repo.

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

log() { printf '%s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }
have_cmd() { command -v "$1" >/dev/null 2>&1; }

# check_deps <module> <cmd>...: warn (never fail) about commands the module
# expects on PATH, so a missing tool is called out up front, in one line.
check_deps() {
  local module=$1 c missing=()
  shift
  for c in "$@"; do have_cmd "$c" || missing+=("$c"); done
  ((${#missing[@]})) && warn "$module: missing ${missing[*]}"
  return 0
}

# Stow only reads .stow-local-ignore from inside a package directory, so the
# repo-root one was never applied. Feed its patterns (plus any per-call extras)
# to stow as --ignore, and to copy mode, so both honour the same list.
_ignore_patterns() {
  [[ -r "$DOTFILES_DIR/.stow-local-ignore" ]] && grep -vE '^[[:space:]]*(#|$)' "$DOTFILES_DIR/.stow-local-ignore"
  (($#)) && printf '%s\n' "$@"
  return 0
}

link_mode() {
  if [[ ${DOTFILES_COPY:-0} == 1 ]]; then
    echo copy
  elif have_cmd stow; then
    echo stow
  else
    echo missing
  fi
}

# Fails with install instructions when there's no Stow and copy mode wasn't asked for.
require_link_mode() {
  [[ $(link_mode) != missing ]] && return 0
  cat >&2 <<'EOF'
ERROR: GNU Stow is required to link dotfiles into $HOME, and it isn't installed.
  Arch/Omarchy:   sudo pacman -S stow
  macOS:          brew install stow
  Debian/Ubuntu:  sudo apt install stow

No Stow available? Rerun with --copy (bin/bootstrap --copy, or DOTFILES_COPY=1 for a
single bin/bootstrap-* script) to COPY the files instead. Copies are not linked:
later changes in ~/dotfiles won't reach $HOME, and edits made in $HOME won't reach git.
EOF
  return 1
}

# stow_package <pkg> [--no-folding] [--ignore=REGEX ...]
stow_package() {
  local pkg=$1
  shift
  local opts=() extra=() a
  for a in "$@"; do
    case $a in
      --ignore=*) extra+=("${a#--ignore=}") ;;
      *) opts+=("$a") ;;
    esac
  done

  # No mapfile and no bare "${empty[@]}" under set -u: macOS ships bash 3.2.
  local ignores=() line
  while IFS= read -r line; do ignores+=("$line"); done < <(_ignore_patterns ${extra[@]+"${extra[@]}"})

  require_link_mode || return 1

  if [[ $(link_mode) == stow ]]; then
    local args=() r
    for r in ${ignores[@]+"${ignores[@]}"}; do args+=("--ignore=$r"); done
    log "Stowing $pkg"
    stow -d "$DOTFILES_DIR" -t "$HOME" ${opts[@]+"${opts[@]}"} ${args[@]+"${args[@]}"} "$pkg"
  else
    _copy_package "$pkg" ${ignores[@]+"${ignores[@]}"}
  fi
}

# Copies the package's git-visible files (tracked + untracked, minus .gitignore'd
# local/generated ones) into $HOME. Unchanged files are skipped; a differing real
# file is backed up first; a symlink in the way is replaced.
_copy_package() {
  local pkg=$1
  shift
  local src="$DOTFILES_DIR/$pkg" rel dst r skip

  warn "COPY MODE: $pkg is being copied, not linked. It will NOT stay in sync with ~/dotfiles."

  while IFS= read -r -d '' rel; do
    rel=${rel#"$pkg"/}
    skip=0
    [[ $rel =~ ^(README|LICENSE|COPYING) ]] && skip=1 # stow's own top-level defaults
    for r in "$@"; do [[ $rel =~ ($r)$ ]] && skip=1; done
    ((skip)) && continue

    dst="$HOME/$rel"
    if [[ -e $dst || -L $dst ]]; then
      cmp -s "$src/$rel" "$dst" && continue
      if [[ -L $dst ]]; then
        rm "$dst"
      else
        mv "$dst" "$dst.bak.$(date +%s)"
        log "Backed up existing $rel"
      fi
    fi
    mkdir -p "$(dirname "$dst")"
    cp -p "$src/$rel" "$dst"
    log "Copied $rel"
  done < <(git -C "$DOTFILES_DIR" ls-files -z --cached --others --exclude-standard -- "$pkg")
}

# True when $1 (live path) already is, or matches, the repo copy $2 — so backup
# helpers leave it alone in both stow mode (symlink into the repo) and copy mode.
same_as_repo() {
  [[ "$(readlink -f "$1")" == "$(readlink -f "$2")" ]] || cmp -s "$1" "$2"
}
