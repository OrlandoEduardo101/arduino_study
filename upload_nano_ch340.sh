#!/bin/bash
# Script para fazer upload no Arduino Nano com CH340C

ENV="test_oled_nano"

echo "=========================================="
echo "  Upload Arduino Nano (CH340C)"
echo "=========================================="
echo ""

# Verifica driver
echo "Verificando driver CH340..."
if lsmod | grep -q ch34; then
    echo "✅ Driver CH340 carregado"
else
    echo "⚠️  Driver CH340 não encontrado"
    echo "   Tentando carregar..."
    sudo modprobe ch341 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "✅ Driver carregado com sucesso"
    else
        echo "❌ Não foi possível carregar o driver"
        echo "   Execute: sudo modprobe ch341"
    fi
fi

echo ""

# Procura porta USB
echo "Procurando Arduino Nano..."
DEVICE=$(ls /dev/ttyUSB* 2>/dev/null | head -1)

if [ -z "$DEVICE" ]; then
    echo "⚠️  Arduino Nano não encontrado em /dev/ttyUSB*"
    echo ""
    echo "Verificando se dispositivo USB está conectado..."
    if lsusb | grep -q "1a86:7523"; then
        echo "✅ Dispositivo CH340 detectado via USB"
        echo "   Mas porta serial não foi criada"
        echo ""
        echo "Tente:"
        echo "  1. Desconecte e reconecte o Arduino Nano"
        echo "  2. Aguarde 3 segundos"
        echo "  3. Execute: ls /dev/ttyUSB*"
        echo "  4. Execute este script novamente"
    else
        echo "❌ Dispositivo CH340 não detectado"
        echo "   Verifique se o Arduino Nano está conectado via USB"
    fi
    exit 1
fi

echo "✅ Arduino Nano encontrado: $DEVICE"

# Ajusta permissões
echo ""
echo "Ajustando permissões..."
if [ ! -r "$DEVICE" ] || [ ! -w "$DEVICE" ]; then
    sudo chmod 666 "$DEVICE" 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "✅ Permissões ajustadas"
    else
        echo "⚠️  Não foi possível ajustar permissões automaticamente"
        echo "   Execute: sudo chmod 666 $DEVICE"
        echo "   Ou adicione seu usuário ao grupo dialout:"
        echo "   sudo usermod -a -G dialout $USER"
    fi
else
    echo "✅ Permissões OK"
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
echo "  4. O timing é crítico - você tem apenas alguns segundos!"
echo ""
sleep 3

echo ""
echo "🚀 Iniciando upload para $DEVICE..."
echo "👆 FIQUE PRONTO PARA PRESSIONAR RESET!"
echo ""

# Faz upload
pio run -e "$ENV" -t upload --upload-port "$DEVICE"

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
    echo "  1. Pressione RESET mais rapidamente durante o upload"
    echo "  2. Tente novamente: ./upload_nano_ch340.sh"
    echo "  3. Verifique se o cabo USB é de dados (não apenas de carga)"
    echo "  4. Tente outra porta USB do computador"
fi

