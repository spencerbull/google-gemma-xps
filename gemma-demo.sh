#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
DEMO_DIR="$SCRIPT_DIR/cookbook/apps/concurrent"
DEMO_SCRIPT="$DEMO_DIR/run.sh"
DEFAULT_SCENARIO="svg"
DEFAULT_TOPIC="technology"

if [ ! -d "$DEMO_DIR" ]; then
  printf 'Missing demo directory: %s\n' "$DEMO_DIR" >&2
  exit 1
fi

if [ ! -f "$DEMO_SCRIPT" ]; then
  printf 'Missing demo launcher: %s\n' "$DEMO_SCRIPT" >&2
  exit 1
fi

SHOW_HELP=0
HAS_SCENARIO=0
HAS_TOPIC=0

for arg in "$@"; do
  case "$arg" in
    --help|-h)
      SHOW_HELP=1
      ;;
    --scenario)
      HAS_SCENARIO=1
      ;;
    --topic)
      HAS_TOPIC=1
      ;;
  esac
done

DEFAULT_ARGS=()
if [ "$SHOW_HELP" -eq 0 ]; then
  if [ "$HAS_SCENARIO" -eq 0 ]; then
    DEFAULT_ARGS+=(--scenario "$DEFAULT_SCENARIO")
  fi
  if [ "$HAS_TOPIC" -eq 0 ]; then
    DEFAULT_ARGS+=(--topic "$DEFAULT_TOPIC")
  fi
fi

exec bash "$DEMO_SCRIPT" "${DEFAULT_ARGS[@]}" "$@"
