#!/usr/bin/env bash
# Run one spec-settle-loop role on another provider's CLI, non-interactively.
#
#   run-role.sh <codex|claude> <model|-> <read|write> <workdir> <prompt-file> <output-file> [extra-writable-dir]
#
# <model> "-" uses the CLI's configured default model.
# "read" gives the role no write access. "write" lets it edit files under <workdir>
# and, when given, <extra-writable-dir>.
# Exits non-zero if the CLI fails or the role produces no final message.

set -euo pipefail

usage() {
  sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//' >&2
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

[ "$#" -le 1 ] || usage
extra_dir=${1:-}
[[ "$output" = /* && "$prompt" = /* ]] || usage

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

umask 077
(set -C; : > "$output") || { echo "run-role: need a new output file" >&2; exit 2; }

case "$provider" in
  codex)
    command -v codex > /dev/null || { echo "run-role: codex CLI not found" >&2; exit 127; }
    # approval_policy=never: a role cannot ask to leave its sandbox. With the user's
    # default policy an automatic approval reviewer can grant that, and a read-only
    # role was observed creating a file.
    args=(exec -c 'approval_policy="never"' -C "$workdir" -o "$output" --color never)
    # Experiments can run in scratch directories outside Git. Keep the sandbox active.
    git -C "$workdir" rev-parse --is-inside-work-tree > /dev/null 2>&1 || args+=(--skip-git-repo-check)
    if [ "$mode" = "read" ]; then
      args+=(-s read-only)
    else
      args+=(-s workspace-write)
    fi
    [ "$model" = "-" ] || args+=(-m "$model")
    [ -z "$extra_dir" ] || args+=(--add-dir "$extra_dir")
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
