#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
COMPOSE_FILE="$SCRIPT_DIR/compose.yaml"

export LLAMA_IMAGE="${LLAMA_IMAGE:-ghcr.io/ggml-org/llama.cpp:server}"
export LLAMA_PORT="${LLAMA_PORT:-8080}"
export LLAMA_CONTEXT="${LLAMA_CONTEXT:-70000}"
export LLAMA_PARALLEL="${LLAMA_PARALLEL:-10}"
export LLAMA_THREADS="${LLAMA_THREADS:-16}"
export LLAMA_HTTP_THREADS="${LLAMA_HTTP_THREADS:-4}"
export MODEL_DIR="${MODEL_DIR:-$SCRIPT_DIR/models}"
export MODEL_FILE="${MODEL_FILE:-gemma-4-26B-A4B-it-UD-Q4_K_M.gguf}"

MODEL_PATH="$MODEL_DIR/$MODEL_FILE"

if ! command -v docker >/dev/null 2>&1; then
  printf 'docker is required\n' >&2
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  printf 'docker compose is required\n' >&2
  exit 1
fi

if [ ! -f "$MODEL_PATH" ]; then
  printf 'Missing model file: %s\n' "$MODEL_PATH" >&2
  printf 'Place %s in %s, run ./download-model.sh, or set MODEL_DIR and MODEL_FILE before starting.\n' "$MODEL_FILE" "$MODEL_DIR" >&2
  exit 1
fi

docker compose -f "$COMPOSE_FILE" up -d --pull missing
docker compose -f "$COMPOSE_FILE" ps

printf 'llama-server is starting on http://127.0.0.1:%s\n' "$LLAMA_PORT"
