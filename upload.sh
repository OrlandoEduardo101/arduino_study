#!/bin/bash
# Script para fazer upload do código para o Pro Micro
# Uso: ./upload.sh [ambiente]
# Exemplo: ./upload.sh promicro16
#          ./upload.sh test_oled

ENV=${1:-promicro16}  # Ambiente padrão: promicro16

echo "Procurando dispositivo Pro Micro..."

# Procura por dispositivos ttyACM, ttyUSB ou ttyS (para Pro Micro)
DEVICE=$(ls /dev/ttyACM* /dev/ttyUSB* /dev/ttyS* 2>/dev/null | head -1)

if [ -z "$DEVICE" ]; then
    echo "❌ Erro: Pro Micro não encontrado!"
    echo ""
    echo "Por favor:"
    echo "  1. Verifique se o Pro Micro está conectado via USB"
    echo "  2. Se você acabou de instalar as regras udev, desconecte e reconecte o dispositivo"
    echo "  3. Aguarde alguns segundos e execute o script novamente"
    exit 1
fi

echo "✅ Dispositivo encontrado: $DEVICE"

# Verifica se as regras udev estão funcionando
if [ -r "$DEVICE" ] && [ -w "$DEVICE" ]; then
    echo "✅ Permissões OK (regras udev ativas)"
else
    echo "⚠️  Aviso: Permissões podem estar incorretas"
    echo "   Tentando ajustar temporariamente..."
    sudo chmod 666 "$DEVICE" 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "✅ Permissões ajustadas temporariamente"
    else
        echo "❌ Erro: Não foi possível ajustar permissões"
        echo "   Tente executar: sudo chmod 666 $DEVICE"
        exit 1
    fi
fi

echo "Fazendo upload do ambiente: $ENV"
echo ""
echo "⚠️  IMPORTANTE: Quando aparecer 'Waiting for the new upload port...'"
echo "   Pressione o botão RESET do Pro Micro DUAS VEZES rapidamente!"
echo "   (Reset duplo - timing é crítico)"
echo ""
sleep 2
pio run -e "$ENV" -t upload
