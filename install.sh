#!/bin/sh
# Installs the breach-check and security-baseline skills for Claude Code, Codex, Kimi Code and
# other agents that read ~/.agents/skills.
#
# Usage: ./install.sh <claude|codex|kimi|agents|all> [--project] [--force]
#
# The target comes first; the options follow it, in any order.
#   --project  installs into the current directory's project folders instead of the home folder.
#   --force    replaces skill folders that already exist. Every new copy is staged first; then
#              each old folder moves to skill-backups/<name>.<timestamp> beside its skills folder,
#              and the staged copy takes its place. If any step fails, the completed moves are
#              rolled back.
# Without --force the script refuses to touch an existing skill folder and installs nothing.
# The user-level kimi target follows KIMI_CODE_HOME (default ~/.kimi-code).
set -eu

nl='
'

usage() {
  echo "usage: $0 <claude|codex|kimi|agents|all> [--project] [--force]"
}

fail_usage() {
  echo "$0: $1" >&2
  usage >&2
  exit 2
}

[ $# -ge 1 ] || fail_usage "missing target"
case $1 in
  -h|--help) usage; exit 0 ;;
  claude|codex|kimi|agents|all) target=$1 ;;
  *) fail_usage "unknown target: $1" ;;
esac
shift

project=0
force=0
for arg in "$@"; do
  case $arg in
    --project)
      [ "$project" -eq 0 ] || fail_usage "repeated option: $arg"
      project=1 ;;
    --force)
      [ "$force" -eq 0 ] || fail_usage "repeated option: $arg"
      force=1 ;;
    *) fail_usage "unknown argument: $arg" ;;
  esac
done

here=$(cd "$(dirname "$0")" && pwd)
if [ "$project" -eq 1 ]; then
  base=$(pwd)
  kimi_dir="$base/.kimi-code/skills"
else
  base=$HOME
  kimi_dir="${KIMI_CODE_HOME:-$HOME/.kimi-code}/skills"
fi

skills=
for file in "$here"/skills/*/SKILL.md; do
  [ -f "$file" ] || { echo "$0: no skills found under $here/skills" >&2; exit 1; }
  skills="$skills $(basename "$(dirname "$file")")"
done

# The destination skills folders become the positional parameters.
case $target in
  claude) set -- "$base/.claude/skills" ;;
  codex|agents) set -- "$base/.agents/skills" ;;
  kimi) set -- "$kimi_dir" ;;
  all) set -- "$base/.claude/skills" "$base/.agents/skills" ;;
esac

# Every destination is checked before anything is copied, so a refusal leaves all folders as they were.
conflicts=0
for dest in "$@"; do
  for name in $skills; do
    if [ -e "$dest/$name" ] || [ -L "$dest/$name" ]; then
      if [ "$force" -eq 0 ]; then
        echo "exists: $dest/$name" >&2
        conflicts=1
      fi
    fi
  done
done
if [ "$conflicts" -eq 1 ]; then
  echo "$0: nothing installed. Re-run with --force to back up and replace the folders above." >&2
  exit 1
fi

works=
cleanup() {
  set -f
  old_ifs=$IFS
  IFS=$nl
  for w in $works; do rm -rf "$w"; done
  IFS=$old_ifs
  set +f
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

# Stage every copy first. Staging sits beside each skills folder, not inside it, so no agent loads
# a half-copied skill.
i=0
for dest in "$@"; do
  i=$((i + 1))
  parent=$(dirname "$dest")
  mkdir -p "$dest"
  work="$parent/.skill-install.$$.$i"
  mkdir "$work"
  works="$works$work$nl"
  for name in $skills; do
    cp -R "$here/skills/$name" "$work/$name"
    [ -f "$work/$name/SKILL.md" ] || { echo "$0: copy of $name failed" >&2; exit 1; }
  done
done

# The journal holds two lines per completed step: the installed path, and its backup or "-".
journal=
rollback() {
  set -f
  old_ifs=$IFS
  IFS=$nl
  # shellcheck disable=SC2086 # the journal is split on newlines on purpose
  set -- $journal
  IFS=$old_ifs
  set +f
  status=0
  while [ $# -ge 2 ]; do
    rm -rf "$1" || status=1
    if [ "$2" != "-" ]; then
      mv "$2" "$1" || { echo "$0: could not restore $1 from $2" >&2; status=1; }
    fi
    shift 2
  done
  return "$status"
}

fail_swap() {
  if rollback; then
    echo "$0: could not install $1; every change is rolled back" >&2
  else
    echo "$0: could not install $1, and the rollback is incomplete (see above)" >&2
  fi
  exit 1
}

stamp=$(date +%Y%m%d-%H%M%S)
report=
i=0
for dest in "$@"; do
  i=$((i + 1))
  parent=$(dirname "$dest")
  work="$parent/.skill-install.$$.$i"
  for name in $skills; do
    if [ -e "$dest/$name" ] || [ -L "$dest/$name" ]; then
      mkdir -p "$parent/skill-backups" || fail_swap "$dest/$name"
      backup="$parent/skill-backups/$name.$stamp"
      if [ -e "$backup" ]; then backup="$backup.$$"; fi
      mv "$dest/$name" "$backup" || fail_swap "$dest/$name"
      journal="$journal$dest/$name$nl$backup$nl"
      mv "$work/$name" "$dest/$name" || fail_swap "$dest/$name"
      report="${report}replaced: $dest/$name (previous copy: $backup)$nl"
    else
      journal="$journal$dest/$name$nl-$nl"
      mv "$work/$name" "$dest/$name" || fail_swap "$dest/$name"
      report="${report}installed: $dest/$name$nl"
    fi
  done
done

printf '%s' "$report"
