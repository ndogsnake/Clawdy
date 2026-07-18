#!/usr/bin/env bash
# Download Huihui-Qwen3-VL-32B-Instruct-abliterated (i1 Q5 quant + vision mmproj)
# from mradermacher's GGUF repos on Hugging Face.
#
# Usage:
#   ./download-huihui-qwen3-vl.sh            # defaults to i1-Q5_K_S (~22 GB)
#   QUANT=i1-Q5_K_M ./download-huihui-qwen3-vl.sh   # slightly larger (~23 GB)
#   DEST=/path/to/models ./download-huihui-qwen3-vl.sh
#
# Requires: pip install -U huggingface_hub

set -euo pipefail

QUANT="${QUANT:-i1-Q5_K_S}"
DEST="${DEST:-$HOME/models/qwen3vl-32b-abliterated}"
I1_REPO="mradermacher/Huihui-Qwen3-VL-32B-Instruct-abliterated-i1-GGUF"
STATIC_REPO="mradermacher/Huihui-Qwen3-VL-32B-Instruct-abliterated-GGUF"

if ! command -v hf >/dev/null 2>&1; then
  echo "hf CLI not found. Install with: pip install -U huggingface_hub" >&2
  exit 1
fi

mkdir -p "$DEST"

echo ">> Downloading ${QUANT} weights from ${I1_REPO} into ${DEST}"
hf download "$I1_REPO" \
  --include "*${QUANT}*" \
  --local-dir "$DEST"

echo ">> Downloading vision mmproj from ${STATIC_REPO} into ${DEST}"
# Prefer f16 mmproj if present — quantized vision encoders lose more quality
# than they save in the ~1 GB they occupy.
hf download "$STATIC_REPO" \
  --include "*mmproj*f16*" \
  --local-dir "$DEST" || \
hf download "$STATIC_REPO" \
  --include "*mmproj*" \
  --local-dir "$DEST"

echo
echo "Done. Files in ${DEST}:"
ls -lh "$DEST"

cat <<EOF

Run with llama.cpp:
  llama-server \\
    --model ${DEST}/*${QUANT}*.gguf \\
    --mmproj ${DEST}/mmproj*.gguf \\
    -ngl 99 -c 16384

If VRAM is split across two cards, add: --split-mode layer
EOF
