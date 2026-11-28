#!/bin/sh
# Installs the breach-check and security-baseline skills for Claude Code, Codex, Kimi Code and other agents that read
# ~/.agents/skills. Usage: ./install.sh [claude|codex|kimi|agents|all] [--project]
# --project installs into the current directory's project folders instead of your home folder.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
target=${1:-all}
base=$HOME
[ "${2:-}" = "--project" ] && base=$(pwd)

copy() {
  mkdir -p "$1"
  for skill in "$here"/skills/*/; do
    name=$(basename "$skill")
    rm -rf "$1/$name"
    cp -R "$skill" "$1/$name"
    echo "installed: $1/$name"
  done
}

case $target in
  claude) copy "$base/.claude/skills" ;;
  codex|agents) copy "$base/.agents/skills" ;;
  kimi) copy "$base/.kimi-code/skills" ;;
  all) copy "$base/.claude/skills"; copy "$base/.agents/skills" ;;
  *) echo "usage: $0 [claude|codex|kimi|agents|all] [--project]"; exit 2 ;;
esac
