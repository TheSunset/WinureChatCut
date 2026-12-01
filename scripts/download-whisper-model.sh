#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
model_dir="Vendor/whisper/models"
model="$model_dir/ggml-large-v3-turbo-q5_0.bin"
checksum="394221709cd5ad1f40c46e6031ca61bce88931e6e088c188294c6d5a55ffa7e2"
url="https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo-q5_0.bin"

mkdir -p "$model_dir"
if [[ -f "$model" ]] && [[ "$(shasum -a 256 "$model" | awk '{print $1}')" == "$checksum" ]]; then
    printf '模型已安装且校验通过：%s\n' "$model"
    exit 0
fi
if [[ -e "$model" ]]; then
    printf '现有模型校验失败，未覆盖：%s\n请检查并移走该文件后重试。\n' "$model" >&2
    exit 1
fi

temp="$(mktemp "$model_dir/.whisper-download.XXXXXXXX")"
trap 'rm -f "$temp"' EXIT
printf '正在下载 Whisper 模型（约 574 MB）…\n'
curl --fail --location --retry 3 --output "$temp" "$url"
if [[ "$(shasum -a 256 "$temp" | awk '{print $1}')" != "$checksum" ]]; then
    printf '模型校验失败，请重试。\n' >&2
    exit 1
fi
mv "$temp" "$model"
printf '模型安装完成：%s\n运行 bash build.sh 将其打包到应用。\n' "$model"
