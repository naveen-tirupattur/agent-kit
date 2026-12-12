#!/usr/bin/env bash
# Wires agent-kit into the user-level config of Claude Code and Codex.
# Usage: install.sh [--uninstall]
#
# Install records everything it changes in $H/.agent-kit-state, one line per
# item: "backup<TAB>path" (path moved to path.bak), "link<TAB>path<TAB>target",
# "created<TAB>path". Uninstall reverses only what that file records.
set -euo pipefail

KIT="$(CDPATH= builtin cd -- "$(dirname -- "$0")" && pwd -P)"
H="${AGENT_KIT_HOME:-$HOME}"
SRC="${AGENT_KIT_SRC:-$H/src}"

MODE=install
if [ $# -gt 1 ]; then
  MODE=bad
elif [ $# -eq 1 ]; then
  case "$1" in
    --uninstall) MODE=uninstall ;;
    *) MODE=bad ;;
  esac
fi
if [ "$MODE" = bad ]; then
  echo "usage: install.sh [--uninstall]" >&2
  exit 2
fi

TAB="$(printf '\t')"
STATE="$H/.agent-kit-state"
AG_DIR="$H/.codex"
AG="$AG_DIR/AGENTS.md"
CL_DIR="$H/.claude"
CL="$CL_DIR/CLAUDE.md"
SCL="$SRC/CLAUDE.md"
SKILL_DIRS="$H/.claude/skills $H/.codex/skills"

# Claude Code reads the shared file through this import line: home-relative
# for the usual checkout, absolute for any other.
USUAL="$(CDPATH= builtin cd -- "$HOME/src/agent-kit" 2>/dev/null && pwd -P || true)"
if [ "$KIT" = "$USUAL" ]; then
  IMPORT='@~/src/agent-kit/AGENTS.md'
else
  IMPORT="@$KIT/AGENTS.md"
fi

die() { echo "error: $*" >&2; exit 1; }
warn() { echo "warning: $*" >&2; }
report() { echo "$1 $2"; }
present() { [ -e "$1" ] || [ -L "$1" ]; }
is_link_to() { [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]; }
record() { printf '%s\t%s\t%s\n' "$1" "$2" "${3:-}" >> "$STATE"; }
recorded_target() {
  awk -F "$TAB" -v p="$1" '$1 == "link" && $2 == p { t = $3 } END { print t }' "$STATE"
}
owned_link() {
  local t
  t="$(recorded_target "$1")"
  [ -n "$t" ] && is_link_to "$1" "$t"
}

# ---- install: check everything first, change nothing ----
install_checks() {
  [ -f "$KIT/AGENTS.md" ] || die "missing $KIT/AGENTS.md"
  if present "$STATE" && [ ! -f "$STATE" ]; then
    die "$STATE exists and is not a regular file"
  fi

  if present "$AG_DIR" && [ ! -d "$AG_DIR" ]; then
    die "$AG_DIR exists and is not a directory"
  fi
  if ! is_link_to "$AG" "$KIT/AGENTS.md" && present "$AG"; then
    if [ ! -f "$AG" ] && [ ! -L "$AG" ]; then
      die "$AG is neither a file nor a symlink"
    fi
    if present "$AG.bak"; then
      die "$AG.bak already exists; refusing to overwrite it"
    fi
  fi

  if present "$CL"; then
    grep -qxF "$IMPORT" "$CL" ||
      die "$CL exists without the line $IMPORT; add that line, then rerun"
  else
    [ -f "$KIT/templates/claude-user.md" ] || die "missing $KIT/templates/claude-user.md"
    if present "$CL_DIR" && [ ! -d "$CL_DIR" ]; then
      die "$CL_DIR exists and is not a directory"
    fi
  fi

  if present "$SCL"; then
    if [ -L "$SCL" ] || [ ! -f "$SCL" ]; then
      die "$SCL is not a regular file"
    fi
    if present "$SCL.bak"; then
      die "$SCL.bak already exists; refusing to overwrite it"
    fi
  fi

  for T in $SKILL_DIRS; do
    if present "$T" && [ ! -d "$T" ]; then
      die "$T exists and is not a directory"
    fi
    for d in "$KIT"/skills/*; do
      [ -d "$d" ] || continue
      P="$T/${d##*/}"
      if ! is_link_to "$P" "$d" && present "$P"; then
        die "$P exists and is not the agent-kit link"
      fi
    done
  done
}

install_apply() {
  if is_link_to "$AG" "$KIT/AGENTS.md"; then
    report unchanged "$AG"
  else
    mkdir -p "$AG_DIR"
    if present "$AG"; then
      mv "$AG" "$AG.bak"
      record backup "$AG"
      report moved "$AG -> $AG.bak"
    fi
    ln -s "$KIT/AGENTS.md" "$AG"
    record link "$AG" "$KIT/AGENTS.md"
    report linked "$AG"
  fi

  if present "$CL"; then
    report unchanged "$CL"
  else
    mkdir -p "$CL_DIR"
    { printf '%s\n' "$IMPORT"; tail -n +2 "$KIT/templates/claude-user.md"; } > "$CL"
    record created "$CL"
    report created "$CL"
  fi

  if present "$SCL"; then
    mv "$SCL" "$SCL.bak"
    record backup "$SCL"
    report moved "$SCL -> $SCL.bak"
  else
    report unchanged "$SCL"
  fi

  for T in $SKILL_DIRS; do
    mkdir -p "$T"
    for d in "$KIT"/skills/*; do
      [ -d "$d" ] || continue
      P="$T/${d##*/}"
      if is_link_to "$P" "$d"; then
        report unchanged "$P"
      else
        ln -s "$d" "$P"
        record link "$P" "$d"
        report linked "$P"
      fi
    done
  done
}

# ---- uninstall: check everything first, change nothing ----
STAMP="$(date +%Y%m%d-%H%M%S)"

uninstall_checks() {
  [ -f "$STATE" ] || return 0
  while IFS="$TAB" read -r kind path target; do
    case "$kind" in
      backup)
        present "$path.bak" ||
          die "$path.bak is missing; restore $path by hand and delete its line from $STATE"
        if present "$path" && ! owned_link "$path"; then
          die "$path exists and is not an agent-kit link; refusing to replace it with $path.bak"
        fi
        ;;
      created)
        if present "$path.agent-kit-removed-$STAMP"; then
          die "$path.agent-kit-removed-$STAMP already exists; rerun in a second"
        fi
        ;;
      link) ;;
      *) die "unknown line in $STATE: $kind" ;;
    esac
  done < "$STATE"
}

uninstall_apply() {
  if [ ! -f "$STATE" ]; then
    echo "nothing recorded in $STATE; nothing to do"
    return 0
  fi
  # Links first, so restored backups can take their place.
  while IFS="$TAB" read -r kind path target; do
    [ "$kind" = link ] || continue
    if is_link_to "$path" "$target"; then
      rm "$path"
      report removed "$path"
    else
      warn "$path no longer links to $target; left in place"
    fi
  done < "$STATE"
  while IFS="$TAB" read -r kind path target; do
    [ "$kind" = backup ] || continue
    mv "$path.bak" "$path"
    report restored "$path"
  done < "$STATE"
  while IFS="$TAB" read -r kind path target; do
    [ "$kind" = created ] || continue
    if present "$path"; then
      mv "$path" "$path.agent-kit-removed-$STAMP"
      report moved "$path -> $path.agent-kit-removed-$STAMP"
    else
      report unchanged "$path"
    fi
  done < "$STATE"
  rm "$STATE"
  report removed "$STATE"
}

if [ "$MODE" = install ]; then
  install_checks
  install_apply
else
  uninstall_checks
  uninstall_apply
fi
