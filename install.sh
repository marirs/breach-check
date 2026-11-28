#!/bin/sh
# Installs the breach-check skill for Claude Code, Codex, Kimi Code and other agents that read
# ~/.agents/skills. Usage: ./install.sh [claude|codex|kimi|agents|all] [--project]
# --project installs into the current directory's project folders instead of your home folder.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
src="$here/skills/breach-check"
target=${1:-all}
base=$HOME
[ "${2:-}" = "--project" ] && base=$(pwd)

copy() {
  mkdir -p "$1"
  rm -rf "$1/breach-check"
  cp -R "$src" "$1/breach-check"
  echo "installed: $1/breach-check"
}

case $target in
  claude) copy "$base/.claude/skills" ;;
  codex|agents) copy "$base/.agents/skills" ;;
  kimi) copy "$base/.kimi-code/skills" ;;
  all) copy "$base/.claude/skills"; copy "$base/.agents/skills" ;;
  *) echo "usage: $0 [claude|codex|kimi|agents|all] [--project]"; exit 2 ;;
esac
