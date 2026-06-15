#!/bin/bash

# Script completo para configurar kernel 6.18 com NVIDIA
# Execute com sudo!

set -e

echo "========================================="
echo "Configuração do Kernel 6.18 + NVIDIA"
echo "========================================="
echo ""

# 1. Verificar se está no diretório do kernel
cd /home/astral/linux || {
    echo "Erro: Diretório /home/astral/linux não encontrado!"
    exit 1
}

# 2. Verificar se já temos os pacotes .deb
echo "Verificando pacotes .deb existentes..."
if ls -la ../linux-image-*.deb 2>/dev/null | grep -q linux-image; then
    echo "Pacotes .deb encontrados!"
    read -p "Deseja usar os pacotes existentes? (s/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Ss]$ ]]; then
        echo "Instalando pacotes .deb existentes..."
        cd ..
        sudo dpkg -i linux-image-*.deb linux-headers-*.deb
        echo "Pacotes instalados!"
        echo ""
        echo "Agora vamos instalar o driver NVIDIA mais novo..."
        echo "Por favor, execute o script install_nvidia_latest.sh separadamente."
        exit 0
    fi
fi

# 3. Configurar o kernel (usando config do kernel atual)
echo "Configurando kernel..."
cp /boot/config-$(uname -r) .config
make olddefconfig

# 4. Compilar o kernel (isso demora!)
echo ""
echo "========================================="
echo "Compilando kernel 6.18..."
echo "Isso vai demorar (15-60 minutos dependendo do PC)!"
echo "========================================="
read -p "Deseja continuar? (s/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Ss]$ ]]; then
    echo "Compilação cancelada."
    exit 0
fi

make -j$(nproc) bindeb-pkg

echo ""
echo "========================================="
echo "Kernel compilado com sucesso!"
echo "========================================="
echo ""

# 5. Instalar os pacotes
echo "Instalando pacotes do kernel..."
cd ..
sudo dpkg -i linux-image-*.deb linux-headers-*.deb

echo ""
echo "========================================="
echo "Kernel 6.18 instalado!"
echo "========================================="
echo ""
echo "Agora você precisa:"
echo "1. Reiniciar o computador"
echo "2. No GRUB, selecionar o kernel 6.18"
echo "3. Depois, executar o script install_nvidia_latest.sh para instalar o driver NVIDIA"
