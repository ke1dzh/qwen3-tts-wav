FROM runpod/base:1.0.3-cuda1281-ubuntu2404

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1 \
    PIP_BREAK_SYSTEM_PACKAGES=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    sox \
    python3-venv \
    python3-dev \
    python3-pip \
    curl \
    libsndfile1 \
    build-essential \
    git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

# === PyTorch + CUDA (запекаем в образ, ~5-7 минут при сборке, но ОДИН раз) ===
RUN pip install torch==2.9.1 torchvision==0.24.1 torchaudio==2.9.1 --index-url https://download.pytorch.org/whl/cu128

# === Flash Attention ===
RUN pip install https://github.com/Dao-AILab/flash-attention/releases/download/v2.8.3/flash_attn-2.8.3+cu12torch2.9cxx11abiTRUE-cp312-cp312-linux_x86_64.whl

# === Qwen3-TTS (клонируем в /opt, чтобы не терять при перезапусках) ===
RUN git clone https://github.com/QwenLM/Qwen3-TTS.git /opt/Qwen3-TTS \
    && cd /opt/Qwen3-TTS \
    && pip install -e .

# === Дополнительные зависимости ===
RUN pip install "runpod>=1.6.0" "boto3>=1.26.0" librosa soundfile hf_transfer

# === Файлы хэндлера ===
COPY handler.py /workspace/handler.py
COPY inference.py /workspace/inference.py
COPY config.py /workspace/config.py
COPY requirements.txt /workspace/requirements.txt

# === requirements.txt (там уже не должно быть torch, но на всякий случай) ===
RUN pip install --no-cache-dir -r /workspace/requirements.txt

# === Запуск сразу хэндлера, без bootstrap ===
CMD ["python", "/workspace/handler.py"]
