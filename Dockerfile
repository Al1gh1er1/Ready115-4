FROM runpod/worker-comfyui:5.5.1-base

# 1. Обновляем comfy-cli до последней версии (очень важно!)
RUN pip install --upgrade pip && \
    pip install --upgrade comfy-cli

# 2. Обновляем ComfyUI до самой свежей версии через comfy-cli
#    Это решает проблему с Qwen3-4B (size mismatch 2560 vs 4096)
RUN comfy update comfyui --confirm-yes && \
    comfy update all --confirm-yes

# 3. Установка кастомных нод (GGUF обязательно для твоего GGUF-UNet)
RUN comfy node install \
    ComfyUI-GGUF@latest \
    comfyui-note@latest \
    --mode remote --exit-on-fail

# 4. Скачивание всех нужных моделей в одном RUN (максимум кэширования)
RUN comfy model download \
    --url https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/vae/ae.safetensors \
    --relative-path models/vae \
    --filename ae.safetensors && \
    comfy model download \
    --url https://huggingface.co/jayn7/Z-Image-Turbo-GGUF/resolve/main/z_image_turbo-Q3_K_M.gguf \
    --relative-path models/unet \
    --filename z_image_turbo-Q3_K_M.gguf && \
    comfy model download \
    --url https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/text_encoders/qwen_3_4b.safetensors \
    --relative-path models/text_encoders \
    --filename qwen_3_4b.safetensors && \
    comfy model download \
    --url https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/diffusion_models/z_image_turbo_bf16.safetensors \
    --relative-path models/diffusion_models \
    --filename z_image_turbo_bf16.safetensors

# Опционально: очистка кэша pip, чтобы образ был меньше
RUN pip cache purge
