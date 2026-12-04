FROM runpod/base:1.0.3-cuda1281-ubuntu2404

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1 \
    PIP_BREAK_SYSTEM_PACKAGES=1 \
    PYTHONUNBUFFERED=1

# Системные зависимости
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

# 1. PyTorch с CUDA 12.8 — запекается в образ (самый большой слой)
RUN pip install torch==2.9.1 torchvision==0.24.1 torchaudio==2.9.1 \
    --index-url https://download.pytorch.org/whl/cu128

# 2. Flash Attention — запекается в образ
RUN pip install https://github.com/Dao-AILab/flash-attention/releases/download/v2.8.3/flash_attn-2.8.3+cu12torch2.9cxx11abiTRUE-cp312-cp312-linux_x86_64.whl

# 3. Клонируем и ставим qwen-tts из исходников
RUN git clone https://github.com/QwenLM/Qwen3-TTS.git /workspace/qwen3-tts-src && \
    cd /workspace/qwen3-tts-src && \
    pip install -e .

# 4. Остальные зависимости из requirements.txt
COPY requirements.txt /workspace/requirements.txt

RUN pip install --no-cache-dir --ignore-installed "cryptography>=50.0.2"
RUN pip install --no-cache-dir -r /workspace/requirements.txt

# 5. Дополнительные зависимости (были в bootstrap)
RUN pip install "boto3>=1.26.0" librosa soundfile hf_transfer

# 6. Модель запекается в образ, чтобы не скачивать её при каждом холодном старте
ENV HF_HOME=/opt/huggingface
RUN python -c "from huggingface_hub import snapshot_download; snapshot_download('Qwen/Qwen3-TTS-12Hz-1.7B-Base')"

# 7. Копируем файлы приложения
COPY handler.py /workspace/handler.py
COPY inference.py /workspace/inference.py
COPY config.py /workspace/config.py
COPY bootstrap.sh /workspace/bootstrap.sh
RUN chmod +x /workspace/bootstrap.sh

CMD ["bash", "/workspace/bootstrap.sh"]
