#!/bin/bash
# Script para forçar criação da porta serial do CH340

echo "=========================================="
echo "  Forçar Criação de Porta CH340"
echo "=========================================="
echo ""

# Para brltty
echo "1. Parando brltty..."
sudo systemctl stop brltty 2>/dev/null

# Remove e recarrega driver ch341
echo "2. Recarregando driver CH341..."
sudo modprobe -r ch341 2>/dev/null
sleep 2
sudo modprobe ch341

# Verifica se dispositivo está conectado
if ! lsusb | grep -q "1a86:7523"; then
    echo ""
    echo "❌ Arduino Nano não está conectado!"
    echo "   Conecte o Arduino Nano via USB e execute novamente"
    exit 1
fi

echo "3. Dispositivo USB detectado:"
lsusb | grep "1a86:7523"

echo ""
echo "4. Aguardando criação da porta serial..."
sleep 3

# Verifica se porta foi criada
if ls /dev/ttyUSB* 2>/dev/null | grep -q ttyUSB; then
    PORTA=$(ls /dev/ttyUSB* 2>/dev/null | head -1)
    echo "✅ Porta serial criada: $PORTA"
    
    echo ""
    echo "5. Ajustando permissões..."
    sudo chmod 666 "$PORTA"
    
    echo ""
    echo "✅ SUCESSO! Porta $PORTA está pronta!"
    echo ""
    echo "Agora você pode fazer upload:"
    echo "  ./upload_nano_ch340.sh"
else
    echo "❌ Porta serial ainda não foi criada"
    echo ""
    echo "Tentando desconectar e reconectar via software..."
    
    # Tenta forçar desconexão/reconexão via sysfs
    USB_DEVICE=$(lsusb | grep "1a86:7523" | awk '{print $2":"$4}' | sed 's/://')
    if [ -n "$USB_DEVICE" ]; then
        echo "   Dispositivo: $USB_DEVICE"
        echo "   (Isso pode não funcionar - desconecte fisicamente o cabo)"
    fi
    
    echo ""
    echo "SOLUÇÃO MANUAL:"
    echo "  1. DESCONECTE fisicamente o Arduino Nano do USB"
    echo "  2. Aguarde 5 segundos"
    echo "  3. RECONECTE o Arduino Nano"
    echo "  4. Aguarde 5 segundos"
    echo "  5. Execute: ls /dev/ttyUSB*"
    echo "  6. Se aparecer /dev/ttyUSB0, execute: ./upload_nano_ch340.sh"
fi

