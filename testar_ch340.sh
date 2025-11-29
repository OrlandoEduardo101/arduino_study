#!/bin/bash
# Script para testar se o CH340 está funcionando

echo "=========================================="
echo "  Teste do CH340"
echo "=========================================="
echo ""

echo "1. Verificando se dispositivo USB está conectado..."
if lsusb | grep -q "1a86:7523"; then
    echo "✅ Dispositivo CH340 detectado via USB"
    DEVICE_USB=$(lsusb | grep "1a86:7523")
    echo "   $DEVICE_USB"
else
    echo "❌ Dispositivo CH340 não detectado"
    echo "   Conecte o Arduino Nano via USB"
    exit 1
fi

echo ""
echo "2. Verificando se porta serial foi criada..."
if ls /dev/ttyUSB* 2>/dev/null | grep -q ttyUSB; then
    PORTA=$(ls /dev/ttyUSB* 2>/dev/null | head -1)
    echo "✅ Porta serial encontrada: $PORTA"
    ls -l "$PORTA"
    
    echo ""
    echo "3. Verificando permissões..."
    if [ -r "$PORTA" ] && [ -w "$PORTA" ]; then
        echo "✅ Permissões OK"
    else
        echo "⚠️  Permissões incorretas"
        echo "   Execute: sudo chmod 666 $PORTA"
    fi
    
    echo ""
    echo "✅ TUDO OK! Você pode fazer upload agora:"
    echo "   ./upload_nano_ch340.sh"
else
    echo "❌ Porta serial NÃO foi criada"
    echo ""
    echo "Possíveis causas:"
    echo "  1. brltty ainda está interferindo"
    echo "  2. Driver ch341 não está funcionando"
    echo ""
    echo "Soluções:"
    echo "  A) Execute: ./fix_brltty_ch340_agressivo.sh"
    echo "     Depois desconecte e reconecte o Nano"
    echo ""
    echo "  B) Ou desabilite brltty completamente:"
    echo "     sudo systemctl stop brltty"
    echo "     sudo systemctl disable brltty"
    echo "     Depois desconecte e reconecte o Nano"
    echo ""
    echo "  C) Verifique logs:"
    echo "     sudo dmesg | tail -20 | grep -i ch340"
fi

echo ""
echo "4. Verificando driver ch341..."
if lsmod | grep -q ch34; then
    echo "✅ Driver ch341 carregado"
    lsmod | grep ch34
else
    echo "❌ Driver ch341 não está carregado"
    echo "   Execute: sudo modprobe ch341"
fi

