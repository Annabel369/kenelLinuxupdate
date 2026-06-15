#!/bin/bash

# Script para instalar o driver NVIDIA mais recente diretamente do site oficial
# Execute com sudo!

set -e

echo "========================================="
echo "Instalador do Driver NVIDIA Mais Recente"
echo "========================================="
echo ""

# Verificar se está como root
if [ "$EUID" -ne 0 ]; then 
    echo "Por favor, execute como root (sudo)"
    exit 1
fi

# Desativar o X Server temporariamente (se estiver rodando)
echo "ATENÇÃO: Este script irá parar o gerenciador de exibição!"
echo "Salve todos os seus trabalhos antes de continuar."
read -p "Deseja continuar? (s/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Ss]$ ]]; then
    echo "Instalação cancelada."
    exit 1
fi

# Parar o gerenciador de exibição
echo "Parando o gerenciador de exibição..."
systemctl stop display-manager || true

# Remover drivers NVIDIA antigos
echo "Removendo drivers NVIDIA antigos..."
apt-get remove --purge nvidia-driver nvidia-kernel-dkms nvidia-driver-bin nvidia-driver-libs firmware-nvidia-gsp -y || true
apt-get autoremove -y || true

# Instalar dependências
echo "Instalando dependências..."
apt-get update
apt-get install build-essential dkms linux-headers-$(uname -r) pkg-config libglvnd-dev -y

# Baixar o driver NVIDIA mais recente (versão 560.x ou superior)
# Você pode alterar a URL para a versão que quiser no site da NVIDIA
NVIDIA_URL="https://us.download.nvidia.com/XFree86/Linux-x86_64/560.35.03/NVIDIA-Linux-x86_64-560.35.03.run"
NVIDIA_FILE="NVIDIA-Linux-x86_64-560.35.03.run"

echo "Baixando driver NVIDIA..."
cd /tmp
wget -O $NVIDIA_FILE $NVIDIA_URL

# Dar permissão de execução
chmod +x $NVIDIA_FILE

# Instalar o driver
echo "Instalando driver NVIDIA..."
./$NVIDIA_FILE --dkms --no-questions --accept-license

echo ""
echo "========================================="
echo "Instalação concluída!"
echo "========================================="
echo ""
echo "Por favor, reinicie o computador para aplicar as alterações."
