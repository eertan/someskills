#!/usr/bin/env bash
# Run one spec-settle-loop role on another provider's CLI, non-interactively.
#
#   run-role.sh <codex|claude> <model|-> <read|write> <workdir> <prompt-file> <output-file> [extra-writable-dir] [-- <cli options>]
#
# <model> "-" uses the CLI's configured default model.
# "read" gives the role no write access. "write" lets it edit files under <workdir>
# and, when given, <extra-writable-dir>.
# Options after "--" are passed to the CLI unchanged. Use them only for what the
# owner approved, such as network access for an experiment.
# Relative paths are resolved against the current directory.
# Exits non-zero if the CLI fails or the role produces no final message.

set -euo pipefail

usage() {
  sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
}

[ "$#" -ge 6 ] || usage

provider=$1
model=$2
mode=$3
workdir=$4
prompt=$5
output=$6
shift 6

extra_dir=""
if [ "$#" -gt 0 ] && [ "$1" != "--" ]; then
  extra_dir=$1
  shift
fi
if [ "$#" -gt 0 ] && [ "$1" = "--" ]; then
  shift
fi
passthrough=("$@")

case "$mode" in
  read | write) ;;
  *) echo "run-role: mode must be read or write, got '$mode'" >&2; exit 2 ;;
esac
[ -d "$workdir" ] || { echo "run-role: no such directory: $workdir" >&2; exit 2; }
[ -s "$prompt" ] || { echo "run-role: prompt file is missing or empty: $prompt" >&2; exit 2; }
if [ -n "$extra_dir" ] && [ ! -d "$extra_dir" ]; then
  echo "run-role: no such directory: $extra_dir" >&2
  exit 2
fi
if [ -n "$extra_dir" ] && [ "$mode" = "read" ]; then
  echo "run-role: an extra writable directory needs write mode" >&2
  exit 2
fi

# The CLIs run from <workdir>, so make every path absolute first.
absolute() { case "$1" in /*) printf '%s\n' "$1" ;; *) printf '%s\n' "$PWD/$1" ;; esac; }
workdir=$(cd "$workdir" && pwd)
prompt=$(absolute "$prompt")
output=$(absolute "$output")
[ -z "$extra_dir" ] || extra_dir=$(cd "$extra_dir" && pwd)

: > "$output"

case "$provider" in
  codex)
    command -v codex > /dev/null || { echo "run-role: codex CLI not found" >&2; exit 127; }
    # approval_policy=never: a role cannot ask to leave its sandbox. With the user's
    # default policy an automatic approval reviewer can grant that, and a read-only
    # role was observed creating a file.
    args=(exec -c 'approval_policy="never"' -C "$workdir" -o "$output" --color never)
    # Codex refuses to start outside a Git repository, where experiments run. The
    # sandbox still applies.
    git -C "$workdir" rev-parse --is-inside-work-tree > /dev/null 2>&1 || args+=(--skip-git-repo-check)
    if [ "$mode" = "read" ]; then
      args+=(-s read-only)
    else
      args+=(-s workspace-write)
    fi
    [ "$model" = "-" ] || args+=(-m "$model")
    [ -z "$extra_dir" ] || args+=(--add-dir "$extra_dir")
    if [ "${#passthrough[@]}" -gt 0 ]; then
      args+=("${passthrough[@]}")
    fi
    # "-" makes codex read the prompt from stdin; its progress goes to stderr.
    codex "${args[@]}" - < "$prompt" >&2
    ;;
  claude)
    command -v claude > /dev/null || { echo "run-role: claude CLI not found" >&2; exit 127; }
    args=(-p --output-format text)
    if [ "$mode" = "read" ]; then
      args+=(--tools "Read,Grep,Glob" --permission-mode dontAsk)
    else
      args+=(--tools "Read,Grep,Glob,Edit,Write,Bash" --permission-mode acceptEdits)
    fi
    [ "$model" = "-" ] || args+=(--model "$model")
    [ -z "$extra_dir" ] || args+=(--add-dir "$extra_dir")
    if [ "${#passthrough[@]}" -gt 0 ]; then
      args+=("${passthrough[@]}")
    fi
    (cd "$workdir" && claude "${args[@]}" < "$prompt" > "$output")
    ;;
  *)
    echo "run-role: provider must be codex or claude, got '$provider'" >&2
    exit 2
    ;;
esac

if ! grep -q "[^[:space:]]" "$output"; then
  echo "run-role: $provider produced no final message" >&2
  exit 1
fi
