#!/usr/bin/env bash
# Stow the shared packages or one of the optional Omarchy profiles.
# Resolve conflicts from a checklist and back up replaced files.

if [ -z "${BASH_VERSION:-}" ]; then exec bash "$0" "$@"; fi

set -eu

dotfiles_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$dotfiles_dir"
case ${1:-} in
  --omarchy|--omarchy-extras)
    dotfiles_dir="$dotfiles_dir/omarchy"
    cd "$dotfiles_dir"
    if [[ $1 == --omarchy ]]; then packages=(desktop/); else packages=(extras/); fi
    ;;
  '')
    packages=()
    for pkg in */; do
      [[ $pkg == omarchy/ ]] && continue
      # Omarchy manages Ghostty's theme include and font itself.
      [[ $pkg == ghostty/ && -d /usr/share/omarchy ]] && continue
      packages+=("$pkg")
    done
    ;;
  *) echo "Usage: ./install.sh [--omarchy|--omarchy-extras]" >&2; exit 2 ;;
esac

backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
ignores=()
overwritten=()
kept=()

esc=$'\033'
reset="$esc[0m" bold="$esc[1m" dim="$esc[2m"
red="$esc[31m" green="$esc[32m" yellow="$esc[33m" cyan="$esc[36m"

run_stow() {
  LC_ALL=C stow --target="$HOME" --no-folding ${ignores[@]+"${ignores[@]}"} "$@" "${packages[@]}"
}

# Print each conflicting target (relative to $HOME), one per line.
conflicts() {
  { run_stow --simulate 2>&1 || true; } | sed -n \
    -e 's/^  \* cannot stow .* over existing target \(.*\) since neither a link nor a directory.*/\1/p' \
    -e 's/^  \* existing target is not owned by stow: \(.*\)/\1/p' \
    -e 's/^  \* cannot stow non-directory .* over existing directory target \(.*\)/\1/p' \
    -e 's/^  \* cannot stow directory .* over existing non-directory target \(.*\)/\1/p'
}

# Path of the file in this repo that would be linked to ~/$1.
source_of() {
  local pkg
  for pkg in "${packages[@]}"; do
    if [ -e "$pkg$1" ] || [ -L "$pkg$1" ]; then
      printf '%s\n' "$dotfiles_dir/$pkg$1"
      return
    fi
  done
}

is_identical() {
  local src
  src=$(source_of "$1")
  [ -n "$src" ] && [ -f "$HOME/$1" ] && [ -f "$src" ] && cmp -s "$HOME/$1" "$src"
}

show_diff() {
  local src
  src=$(source_of "$1")
  if [ -z "$src" ]; then
    echo "couldn't find the dotfiles version of ~/$1"
  elif is_identical "$1"; then
    echo "~/$1 is the same as the dotfiles version"
  elif command -v git >/dev/null 2>&1; then
    git diff --no-index -- "$HOME/$1" "$src" || true
  else
    diff -ru -- "$HOME/$1" "$src" || true
  fi
}

regex_escape() {
  printf '%s' "$1" | sed 's/[][\\.*^$+?(){}|]/\\&/g'
}

restore_terminal() {
  printf '%s' "$esc[?25h" 2>/dev/null >/dev/tty || true
  stty echo 2>/dev/null </dev/tty || true
}
trap restore_terminal EXIT
trap 'exit 130' INT TERM

# Checklist over $items; toggles $selected (1 = overwrite).
pick_overwrites() {
  local n=${#items[@]} cur=0 top=0 drawn=0 rows key rest i box label note all
  rows=$(( $(tput lines 2>/dev/null || echo 24) - 4 ))
  [ "$rows" -lt 3 ] && rows=3
  [ "$rows" -gt "$n" ] && rows=$n

  exec 3>/dev/tty
  printf '%s' "$esc[?25l" >&3

  while :; do
    [ "$cur" -lt "$top" ] && top=$cur
    [ "$cur" -ge $((top + rows)) ] && top=$((cur - rows + 1))

    [ "$drawn" -gt 0 ] && printf '%s' "$esc[${drawn}A" >&3
    printf '\r%s' "$esc[J" >&3
    printf '%s◆%s  %sThese files already exist. Pick the ones to overwrite:%s\n' "$cyan" "$reset" "$bold" "$reset" >&3
    for ((i = top; i < top + rows; i++)); do
      if [ "${selected[i]}" = 1 ]; then box="$green◼$reset"
      elif [ "$i" = "$cur" ]; then box="$cyan◻$reset"
      else box="$dim◻$reset"
      fi
      if [ "$i" = "$cur" ]; then label="~/${items[i]}"; else label="$dim~/${items[i]}$reset"; fi
      note=''
      [ "${same[i]}" = 1 ] && note=" $dim(same as dotfiles)$reset"
      printf '%s│%s  %s %s%s\n' "$cyan" "$reset" "$box" "$label" "$note" >&3
    done
    printf '%s└%s  %s' "$cyan" "$reset" "$dim" >&3
    [ "$rows" -lt "$n" ] && printf '%s-%s of %s · ' $((top + 1)) $((top + rows)) "$n" >&3
    printf '↑/↓ move · space select · a all · d diff · enter confirm · q quit%s\n' "$reset" >&3
    drawn=$((rows + 2))

    IFS= read -rsn1 key </dev/tty || key=q
    case $key in
      "$esc")
        IFS= read -rsn2 -t 1 rest </dev/tty || rest=''
        case $rest in
          '[A' | OA) cur=$(((cur - 1 + n) % n)) ;;
          '[B' | OB) cur=$(((cur + 1) % n)) ;;
        esac
        ;;
      k) cur=$(((cur - 1 + n) % n)) ;;
      j) cur=$(((cur + 1) % n)) ;;
      ' ') selected[cur]=$((1 - selected[cur])) ;;
      a)
        all=1
        for ((i = 0; i < n; i++)); do [ "${selected[i]}" = 0 ] && all=0; done
        for ((i = 0; i < n; i++)); do selected[i]=$((1 - all)); done
        ;;
      d)
        printf '%s\r%s' "$esc[${drawn}A" "$esc[J" >&3
        printf '%s' "$esc[?25h" >&3
        show_diff "${items[cur]}" </dev/tty >&3
        printf '%s\n' "$esc[?25l" >&3
        drawn=0
        ;;
      '') break ;;
      q)
        printf '%s\r%s' "$esc[${drawn}A" "$esc[J" >&3
        printf '%s■%s  Cancelled, nothing was changed\n' "$red" "$reset" >&3
        exit 1
        ;;
    esac
  done

  # Collapse the checklist into a one-line answer.
  printf '%s\r%s' "$esc[${drawn}A" "$esc[J" >&3
  local picked=()
  for ((i = 0; i < n; i++)); do [ "${selected[i]}" = 1 ] && picked+=("~/${items[i]}"); done
  if [ ${#picked[@]} -eq 0 ]; then
    printf '%s◇%s  Overwrite: %snone%s\n' "$green" "$reset" "$dim" "$reset" >&3
  else
    printf '%s◇%s  Overwrite: %s%s%s\n' "$green" "$reset" "$dim" "$(IFS=,; echo "${picked[*]}" | sed 's/,/, /g')" "$reset" >&3
  fi
  exec 3>&-
}

prev=''
while :; do
  list=$(conflicts)
  [ -n "$list" ] || break

  if [ "$list" = "$prev" ]; then
    echo "couldn't resolve these conflicts:" >&2
    printf '%s\n' "$list" | sed 's|^|  ~/|' >&2
    exit 1
  fi
  prev=$list

  if ! (: </dev/tty) 2>/dev/null; then
    echo "these files would be overwritten; run install.sh from a terminal to choose:" >&2
    printf '%s\n' "$list" | sed 's|^|  ~/|' >&2
    exit 1
  fi

  items=() selected=() same=()
  while IFS= read -r target; do
    items+=("$target")
    # Overwriting an identical file loses nothing, so tick those up front.
    if is_identical "$target"; then same+=(1) selected+=(1); else same+=(0) selected+=(0); fi
  done <<<"$list"

  pick_overwrites

  for i in "${!items[@]}"; do
    target=${items[i]}
    if [ "${selected[i]}" = 1 ]; then
      mkdir -p "$(dirname -- "$backup_dir/$target")"
      mv -- "$HOME/$target" "$backup_dir/$target"
      overwritten+=("$target")
    else
      ignores+=("--ignore=^$(regex_escape "$target")")
      kept+=("$target")
    fi
  done
done

run_stow

if [ -t 1 ]; then g=$green b=$bold d=$dim r=$reset; else g='' b='' d='' r=''; fi
echo
echo "${g}✓${r} ${b}dotfiles linked${r}"
if [ ${#overwritten[@]} -gt 0 ]; then
  echo "  overwrote ${#overwritten[@]} file(s), old versions are in ${d}~${backup_dir#"$HOME"}${r}"
fi
if [ ${#kept[@]} -gt 0 ]; then
  echo "  kept your versions of:"
  printf '    ~/%s\n' "${kept[@]}"
fi
