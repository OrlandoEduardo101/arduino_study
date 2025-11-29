#!/bin/bash
# Script para corrigir conflito entre brltty e CH340

echo "=========================================="
echo "  Corrigindo Conflito brltty/CH340"
echo "=========================================="
echo ""
echo "O brltty está 'roubando' o dispositivo CH340."
echo "Vamos criar uma regra udev para que o brltty ignore o CH340."
echo ""

# Para os serviços brltty
echo "Parando serviços brltty..."
sudo systemctl stop brltty 2>/dev/null
sudo systemctl stop brltty-udev 2>/dev/null
sudo systemctl disable brltty 2>/dev/null
sudo systemctl disable brltty-udev 2>/dev/null

# Cria regra udev melhorada para desabilitar brltty no CH340
echo "Criando regra udev melhorada..."
sudo tee /etc/udev/rules.d/99-brltty-ignore-ch340.rules > /dev/null << 'EOF'
# Desabilita brltty para dispositivos CH340 (Arduino Nano)
# ID do CH340: 1a86:7523
SUBSYSTEM=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", ENV{BRLTTY_BRAILLE_DRIVER}=""
SUBSYSTEM=="tty", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", ENV{BRLTTY_BRAILLE_DRIVER}=""
# Impede que brltty seja iniciado para este dispositivo
ACTION=="add", SUBSYSTEM=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", RUN+="/bin/sh -c 'systemctl stop brltty brltty-udev 2>/dev/null || true'"
EOF

if [ $? -eq 0 ]; then
    echo "✅ Regra udev criada com sucesso!"
else
    echo "❌ Erro ao criar regra udev"
    exit 1
fi

echo ""
echo "Recarregando regras udev..."
sudo udevadm control --reload-rules
sudo udevadm trigger

if [ $? -eq 0 ]; then
    echo "✅ Regras recarregadas!"
else
    echo "❌ Erro ao recarregar regras"
    exit 1
fi

echo ""
echo "=========================================="
echo "  PRÓXIMOS PASSOS"
echo "=========================================="
echo ""
echo "1. DESCONECTE o Arduino Nano do USB"
echo "2. Aguarde 2 segundos"
echo "3. RECONECTE o Arduino Nano"
echo "4. Aguarde 3 segundos"
echo "5. Execute: ls /dev/ttyUSB*"
echo "6. Se aparecer /dev/ttyUSB0, execute: ./upload_nano_ch340.sh"
echo ""
echo "Agora o brltty não vai mais interferir com o CH340!"

