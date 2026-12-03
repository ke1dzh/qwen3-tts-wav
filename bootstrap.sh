#!/bin/bash
set -e

echo "=== Qwen3-TTS RunPod Serverless Bootstrap ==="

# Создаём директории на volume (модели, output, audio_prompts)
mkdir -p /runpod-volume/Qwen3-TTS/{models,output,audio_prompts}

# Всё уже установлено в образе — просто запускаем handler
echo "Starting Qwen3-TTS handler..."
exec python /workspace/handler.py
