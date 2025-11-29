#!/bin/bash
# Solução imediata: desabilita brltty-udev e força recriação

echo "=========================================="
echo "  Solução Imediata CH340"
echo "=========================================="
echo ""

echo "1. Desabilitando todos os serviços brltty..."
sudo systemctl stop brltty 2>/dev/null
sudo systemctl stop brltty-udev 2>/dev/null
sudo systemctl disable brltty 2>/dev/null
sudo systemctl disable brltty-udev 2>/dev/null
echo "✅ Serviços desabilitados"

echo ""
echo "2. Atualizando regra udev..."
sudo tee /etc/udev/rules.d/99-brltty-ignore-ch340.rules > /dev/null << 'EOF'
# Desabilita brltty para dispositivos CH340 (Arduino Nano)
SUBSYSTEM=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", ENV{BRLTTY_BRAILLE_DRIVER}=""
SUBSYSTEM=="tty", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", ENV{BRLTTY_BRAILLE_DRIVER}=""
ACTION=="add", SUBSYSTEM=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", RUN+="/bin/sh -c 'systemctl stop brltty brltty-udev 2>/dev/null || true'"
EOF
echo "✅ Regra udev atualizada"

echo ""
echo "3. Recarregando regras udev..."
sudo udevadm control --reload-rules
sudo udevadm trigger
echo "✅ Regras recarregadas"

echo ""
echo "4. Recarregando driver CH341..."
sudo modprobe -r ch341 2>/dev/null
sleep 2
sudo modprobe ch341
echo "✅ Driver recarregado"

echo ""
echo "=========================================="
echo "  AÇÃO NECESSÁRIA"
echo "=========================================="
echo ""
echo "⚠️  DESCONECTE E RECONECTE O ARDUINO NANO AGORA!"
echo ""
echo "1. DESCONECTE fisicamente o Arduino Nano do USB"
echo "2. Aguarde 5 segundos"
echo "3. RECONECTE o Arduino Nano"
echo "4. Aguarde 5 segundos"
echo "5. Execute: ls /dev/ttyUSB*"
echo ""
echo "Se aparecer /dev/ttyUSB0, está funcionando! 🎉"
echo "Depois execute: ./upload_nano_ch340.sh"

