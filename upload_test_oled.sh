#!/bin/bash
# Script para fazer upload do teste do OLED com ajuda para reset duplo

ENV="test_oled"

echo "=========================================="
echo "  Upload do Teste OLED - Pro Micro"
echo "=========================================="
echo ""

# Procura dispositivo
echo "Procurando dispositivo Pro Micro..."
DEVICE=$(ls /dev/ttyACM* /dev/ttyUSB* 2>/dev/null | head -1)

if [ -z "$DEVICE" ]; then
    echo "⚠️  Pro Micro não encontrado em /dev/ttyACM* ou /dev/ttyUSB*"
    echo "   Verificando /dev/ttyS*..."
    DEVICE=$(ls /dev/ttyS* 2>/dev/null | head -1)
    if [ -z "$DEVICE" ]; then
        echo "❌ Nenhum dispositivo encontrado!"
        echo ""
        echo "Por favor:"
        echo "  1. Conecte o Pro Micro via USB"
        echo "  2. Aguarde alguns segundos"
        echo "  3. Execute este script novamente"
        exit 1
    fi
fi

echo "✅ Dispositivo encontrado: $DEVICE"

# Ajusta permissões
if [ ! -r "$DEVICE" ] || [ ! -w "$DEVICE" ]; then
    echo "Ajustando permissões..."
    sudo chmod 666 "$DEVICE" 2>/dev/null
fi

echo ""
echo "=========================================="
echo "  INSTRUÇÕES PARA RESET DUPLO"
echo "=========================================="
echo ""
echo "1. O upload vai começar em 3 segundos..."
echo "2. Quando aparecer 'Waiting for the new upload port...'"
echo "3. Pressione o botão RESET do Pro Micro DUAS VEZES rapidamente!"
echo "4. O timing é crítico - seja rápido!"
echo ""
echo "Preparando..."
sleep 3

echo ""
echo "🚀 Iniciando upload..."
echo "   👆 FIQUE PRONTO PARA PRESSIONAR RESET DUAS VEZES!"
echo ""

# Faz upload
pio run -e "$ENV" -t upload

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Upload concluído com sucesso!"
    echo ""
    echo "Agora você pode abrir o Serial Monitor:"
    echo "  pio device monitor -e $ENV"
else
    echo ""
    echo "❌ Upload falhou!"
    echo ""
    echo "Tente novamente:"
    echo "  1. Desconecte e reconecte o Pro Micro"
    echo "  2. Execute: ./upload_test_oled.sh"
    echo "  3. Pressione RESET duas vezes MAIS RAPIDAMENTE"
fi

