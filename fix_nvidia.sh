#!/bin/bash

# Script para aplicar patch no NVIDIA 550 para kernel 6.18
# Execute com sudo!

echo "Aplicando patch no driver NVIDIA..."

# Copiar o arquivo modificado
cp /home/astral/Documents/trae_projects/a/nvidia-drm-fb.c /var/lib/dkms/nvidia-current/550.163.01/build/nvidia-drm/nvidia-drm-fb.c

echo "Arquivo copiado com sucesso!"
echo "Compilando módulo NVIDIA para kernel 6.18..."

# Compilar o módulo usando o diretório fonte do kernel
dkms build nvidia-current/550.163.01 -k 6.18.0 --kernelsourcedir=/home/astral/linux

if [ $? -eq 0 ]; then
    echo "Compilação bem-sucedida!"
    echo "Instalando módulo..."
    dkms install nvidia-current/550.163.01 -k 6.18.0
else
    echo "Erro na compilação!"
fi
