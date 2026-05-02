#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

export MODEL_DIR="${MODEL_DIR:-$SCRIPT_DIR/models}"
export MODEL_REPO="${MODEL_REPO:-unsloth/gemma-4-26B-A4B-it-GGUF}"
export MODEL_FILE="${MODEL_FILE:-gemma-4-26B-A4B-it-UD-Q4_K_M.gguf}"
export HF_MAX_WORKERS="${HF_MAX_WORKERS:-8}"

mkdir -p "$MODEL_DIR"

if command -v hf >/dev/null 2>&1; then
  HF_CMD=(hf)
elif command -v uvx >/dev/null 2>&1; then
  HF_CMD=(uvx --from huggingface_hub hf)
else
  printf 'Hugging Face CLI not found. Install `hf` or `uvx` first.\n' >&2
  exit 1
fi

DOWNLOAD_CMD=(
  "${HF_CMD[@]}"
  download
  "$MODEL_REPO"
  "$MODEL_FILE"
  --repo-type
  model
  --local-dir
  "$MODEL_DIR"
  --max-workers
  "$HF_MAX_WORKERS"
)

if [ -n "${HF_TOKEN:-}" ]; then
  DOWNLOAD_CMD+=(--token "$HF_TOKEN")
fi

DOWNLOAD_CMD+=("$@")

printf 'Downloading %s from %s into %s\n' "$MODEL_FILE" "$MODEL_REPO" "$MODEL_DIR"
"${DOWNLOAD_CMD[@]}"
