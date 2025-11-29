#!/bin/bash
# Script para remover brltty completamente (se você não precisa dele)

echo "=========================================="
echo "  Remover brltty Completamente"
echo "=========================================="
echo ""
echo "⚠️  ATENÇÃO: Este script remove o brltty do sistema."
echo "   Só faça isso se você NÃO usa leitores de tela Braille!"
echo ""
read -p "Tem certeza que deseja continuar? (s/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[SsYy]$ ]]; then
    echo "Cancelado."
    exit 1
fi

echo ""
echo "1. Parando serviço brltty..."
sudo systemctl stop brltty 2>/dev/null
sudo systemctl disable brltty 2>/dev/null

echo "2. Removendo pacote brltty..."
sudo apt remove --purge brltty -y 2>/dev/null || echo "   (brltty pode não estar instalado como pacote)"

echo "3. Criando regra udev para bloquear brltty no CH340..."
sudo tee /etc/udev/rules.d/99-brltty-ignore-ch340.rules > /dev/null << 'EOF'
# Bloqueia brltty para dispositivos CH340 (Arduino Nano)
# ID do CH340: 1a86:7523
SUBSYSTEM=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", ENV{BRLTTY_BRAILLE_DRIVER}=""
SUBSYSTEM=="tty", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", ENV{BRLTTY_BRAILLE_DRIVER}=""
# Impede que brltty seja iniciado para este dispositivo
ACTION=="add", SUBSYSTEM=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", RUN+="/bin/sh -c 'systemctl stop brltty 2>/dev/null || true'"
EOF

echo "✅ Regra udev criada"

echo ""
echo "4. Recarregando regras udev..."
sudo udevadm control --reload-rules
sudo udevadm trigger

echo ""
echo "5. Recarregando driver CH341..."
sudo modprobe -r ch341 2>/dev/null
sleep 2
sudo modprobe ch341

echo ""
echo "=========================================="
echo "  PRÓXIMOS PASSOS OBRIGATÓRIOS"
echo "=========================================="
echo ""
echo "⚠️  IMPORTANTE: Você DEVE desconectar e reconectar fisicamente!"
echo ""
echo "1. DESCONECTE o Arduino Nano do USB AGORA"
echo "2. Aguarde 5 segundos"
echo "3. RECONECTE o Arduino Nano"
echo "4. Aguarde 5 segundos"
echo "5. Execute: ls /dev/ttyUSB*"
echo "6. Se aparecer /dev/ttyUSB0, execute: ./upload_nano_ch340.sh"
echo ""
echo "✅ brltty foi removido/desabilitado completamente!"

