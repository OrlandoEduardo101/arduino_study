#!/bin/bash
# Script para fazer upload do teste do OLED no Arduino Nano

ENV="test_oled_nano"

echo "=========================================="
echo "  Upload do Teste OLED - Arduino Nano"
echo "=========================================="
echo ""

# Procura dispositivo
echo "Procurando dispositivo Arduino Nano..."
DEVICE=$(ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null | head -1)

if [ -z "$DEVICE" ]; then
    echo "⚠️  Arduino Nano não encontrado em /dev/ttyUSB* ou /dev/ttyACM*"
    echo ""
    echo "Listando todas as portas disponíveis:"
    pio device list 2>/dev/null || echo "  (execute 'pio device list' manualmente)"
    echo ""
    echo "Por favor:"
    echo "  1. Conecte o Arduino Nano via USB"
    echo "  2. Aguarde alguns segundos"
    echo "  3. Execute: pio device list"
    echo "  4. Identifique a porta do Nano (geralmente /dev/ttyUSB0 ou /dev/ttyACM0)"
    echo "  5. Execute: pio run -e test_oled_nano -t upload --upload-port /dev/ttyUSB0"
    echo ""
    read -p "Deseja continuar mesmo assim? (s/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[SsYy]$ ]]; then
        exit 1
    fi
    # Tenta usar a porta detectada automaticamente pelo PlatformIO
    DEVICE=""
else
    echo "✅ Dispositivo encontrado: $DEVICE"
fi

# Ajusta permissões
if [ ! -r "$DEVICE" ] || [ ! -w "$DEVICE" ]; then
    echo "Ajustando permissões..."
    sudo chmod 666 "$DEVICE" 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "✅ Permissões ajustadas"
    else
        echo "⚠️  Não foi possível ajustar permissões automaticamente"
        echo "   Tente: sudo chmod 666 $DEVICE"
    fi
fi

echo ""
echo "=========================================="
echo "  INSTRUÇÕES IMPORTANTES"
echo "=========================================="
echo ""
echo "⚠️  O Arduino Nano precisa ser RESETADO manualmente!"
echo ""
echo "PROCESSO:"
echo "  1. O upload vai começar em 3 segundos..."
echo "  2. Quando aparecer 'Uploading...' ou 'Connecting...'"
echo "  3. Pressione o botão RESET do Arduino Nano RAPIDAMENTE"
echo "  4. O timing é crítico - seja rápido!"
echo ""
echo "ALTERNATIVA (mais confiável):"
echo "  1. Pressione RESET do Nano AGORA"
echo "  2. Execute o upload imediatamente após soltar o RESET"
echo ""
sleep 3

echo ""
echo "🚀 Iniciando upload..."
echo "👆 FIQUE PRONTO PARA PRESSIONAR RESET!"
echo ""

# Faz upload (com porta específica se encontrada)
if [ -n "$DEVICE" ]; then
    pio run -e "$ENV" -t upload --upload-port "$DEVICE"
else
    pio run -e "$ENV" -t upload
fi

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Upload concluído com sucesso!"
    echo ""
    echo "Agora você pode abrir o Serial Monitor:"
    echo "  pio device monitor -e $ENV"
    echo ""
    echo "O display OLED deve mostrar:"
    echo "  Teste OLED"
    echo "  96x16 OK!"
else
    echo ""
    echo "❌ Upload falhou!"
    echo ""
    echo "Possíveis soluções:"
    echo "  1. Verifique se o cabo USB está conectado corretamente"
    echo "  2. Tente pressionar RESET do Nano antes do upload"
    echo "  3. Verifique se a porta está correta: $DEVICE"
    echo "  4. Tente forçar a porta: pio run -e $ENV -t upload --upload-port $DEVICE"
fi

