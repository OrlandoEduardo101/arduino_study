#!/bin/bash
# Script para instalar regras udev permanentes para o Pro Micro
# Isso resolve o problema de permissões definitivamente

echo "Instalando regras udev para dispositivos Arduino/Pro Micro..."
echo ""

# Cria a regra udev
sudo bash -c 'cat > /etc/udev/rules.d/99-platformio-arduino.rules << EOF
# PlatformIO udev rules for Arduino/Pro Micro devices
SUBSYSTEM=="tty", ATTRS{idVendor}=="2341", MODE="0666", GROUP="dialout"
SUBSYSTEM=="tty", ATTRS{idVendor}=="1b4f", MODE="0666", GROUP="dialout"
SUBSYSTEM=="tty", ATTRS{idVendor}=="239a", MODE="0666", GROUP="dialout"
EOF'

if [ $? -eq 0 ]; then
    echo "✅ Regra udev criada!"
    echo ""
    echo "Recarregando regras udev..."
    sudo udevadm control --reload-rules
    sudo udevadm trigger
    
    echo ""
    echo "✅ Regras instaladas com sucesso!"
    echo ""
    echo "Agora você pode:"
    echo "  1. Desconectar e reconectar o Pro Micro"
    echo "  2. Executar: ./upload.sh"
    echo ""
    echo "Ou fazer upload diretamente:"
    echo "  pio run -e promicro16 -t upload"
else
    echo "❌ Erro ao instalar regras udev"
    exit 1
fi

