#!/usr/bin/env bash
# Wires agent-kit into the user-level config of Claude Code and Codex.
# Usage: install.sh [--uninstall]
set -euo pipefail

KIT="$(builtin cd "$(dirname "$0")" && pwd -P)"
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

AG_DIR="$H/.codex"
AG="$AG_DIR/AGENTS.md"
AG_BAK="$AG.bak"
CL_DIR="$H/.claude"
CL="$CL_DIR/CLAUDE.md"
CL_REMOVED="$CL.agent-kit-removed"
SCL="$SRC/CLAUDE.md"
SCL_BAK="$SCL.bak"

die() { echo "error: $*" >&2; exit 1; }
warn() { echo "warning: $*" >&2; }
report() { echo "$1 $2"; }
present() { [ -e "$1" ] || [ -L "$1" ]; }
is_kit_link() { [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]; }

# ---- install: check everything first, change nothing ----
install_checks() {
  [ -f "$KIT/AGENTS.md" ] || die "missing $KIT/AGENTS.md"

  if present "$AG_DIR" && [ ! -d "$AG_DIR" ]; then
    die "$AG_DIR exists and is not a directory"
  fi
  if ! is_kit_link "$AG" "$KIT/AGENTS.md" && present "$AG"; then
    if [ ! -f "$AG" ] && [ ! -L "$AG" ]; then
      die "$AG is neither a file nor a symlink"
    fi
    if present "$AG_BAK"; then
      die "$AG_BAK already exists; refusing to overwrite it"
    fi
  fi

  if ! present "$CL"; then
    [ -f "$KIT/templates/claude-user.md" ] || die "missing $KIT/templates/claude-user.md"
    if present "$CL_DIR" && [ ! -d "$CL_DIR" ]; then
      die "$CL_DIR exists and is not a directory"
    fi
  fi

  if present "$SCL"; then
    if [ -L "$SCL" ] || [ ! -f "$SCL" ]; then
      die "$SCL is not a regular file"
    fi
    if present "$SCL_BAK"; then
      die "$SCL_BAK already exists; refusing to overwrite it"
    fi
  fi

  for T in "$H/.claude/skills" "$H/.codex/skills"; do
    if present "$T" && [ ! -d "$T" ]; then
      die "$T exists and is not a directory"
    fi
    for d in "$KIT"/skills/*; do
      [ -d "$d" ] || continue
      name="${d##*/}"
      P="$T/$name"
      if is_kit_link "$P" "$KIT/skills/$name"; then
        continue
      fi
      if present "$P"; then
        die "$P exists and is not the agent-kit link"
      fi
    done
  done
}

install_apply() {
  if is_kit_link "$AG" "$KIT/AGENTS.md"; then
    report unchanged "$AG"
  else
    mkdir -p "$AG_DIR"
    if present "$AG"; then
      mv "$AG" "$AG_BAK"
      report moved "$AG -> $AG_BAK"
    fi
    ln -s "$KIT/AGENTS.md" "$AG"
    report linked "$AG"
  fi

  if present "$CL"; then
    report unchanged "$CL"
    if ! grep -qxF '@~/src/agent-kit/AGENTS.md' "$CL" 2>/dev/null; then
      warn "$CL does not contain the line @~/src/agent-kit/AGENTS.md"
    fi
  else
    mkdir -p "$CL_DIR"
    cp "$KIT/templates/claude-user.md" "$CL"
    report created "$CL"
  fi

  if present "$SCL"; then
    mv "$SCL" "$SCL_BAK"
    report moved "$SCL -> $SCL_BAK"
  else
    report unchanged "$SCL"
  fi

  for T in "$H/.claude/skills" "$H/.codex/skills"; do
    mkdir -p "$T"
    for d in "$KIT"/skills/*; do
      [ -d "$d" ] || continue
      name="${d##*/}"
      P="$T/$name"
      if is_kit_link "$P" "$KIT/skills/$name"; then
        report unchanged "$P"
      else
        ln -s "$KIT/skills/$name" "$P"
        report linked "$P"
      fi
    done
  done
}

# ---- uninstall: check everything first, change nothing ----
uninstall_checks() {
  if present "$AG_BAK" && present "$AG" && ! is_kit_link "$AG" "$KIT/AGENTS.md"; then
    die "$AG_BAK exists and $AG is not the agent-kit link; refusing to overwrite $AG"
  fi
  if present "$CL" && present "$CL_REMOVED"; then
    die "$CL_REMOVED already exists; refusing to overwrite it"
  fi
}

uninstall_apply() {
  for T in "$H/.claude/skills" "$H/.codex/skills"; do
    for d in "$KIT"/skills/*; do
      [ -d "$d" ] || continue
      name="${d##*/}"
      P="$T/$name"
      tgt=""
      if [ -L "$P" ]; then
        tgt="$(readlink "$P")"
      fi
      case "$tgt" in
        "$KIT/skills/"*)
          rm "$P"
          report removed "$P"
          ;;
        *)
          report unchanged "$P"
          ;;
      esac
    done
  done

  if is_kit_link "$AG" "$KIT/AGENTS.md"; then
    rm "$AG"
    report removed "$AG"
  else
    report unchanged "$AG"
  fi
  if present "$AG_BAK"; then
    mv "$AG_BAK" "$AG"
    report restored "$AG"
  else
    report unchanged "$AG_BAK"
  fi

  if present "$CL"; then
    mv "$CL" "$CL_REMOVED"
    report moved "$CL -> $CL_REMOVED"
  else
    report unchanged "$CL"
  fi

  if present "$SCL_BAK"; then
    if present "$SCL"; then
      warn "$SCL exists; leaving $SCL_BAK in place"
      report unchanged "$SCL_BAK"
    else
      mv "$SCL_BAK" "$SCL"
      report restored "$SCL"
    fi
  else
    report unchanged "$SCL_BAK"
  fi
}

if [ "$MODE" = install ]; then
  install_checks
  install_apply
else
  uninstall_checks
  uninstall_apply
fi
