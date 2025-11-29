#!/bin/bash
# Script para detectar quando o Arduino Nano é conectado

echo "=========================================="
echo "  Detector de Arduino Nano"
echo "=========================================="
echo ""

echo "1. DESCONECTE o Arduino Nano do USB"
echo "   Pressione ENTER quando estiver desconectado..."
read

echo ""
echo "Verificando portas antes de conectar..."
PORTA_ANTES=$(ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null | sort)

echo ""
echo "2. CONECTE o Arduino Nano no USB AGORA"
echo "   Aguarde 3 segundos..."
sleep 3

echo ""
echo "Verificando portas depois de conectar..."
PORTA_DEPOIS=$(ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null | sort)

echo ""
echo "=========================================="
echo "  RESULTADO"
echo "=========================================="

if [ -z "$PORTA_ANTES" ] && [ -z "$PORTA_DEPOIS" ]; then
    echo "❌ Nenhuma porta USB encontrada!"
    echo ""
    echo "Possíveis problemas:"
    echo "  1. Arduino Nano não está conectado"
    echo "  2. Driver USB não instalado"
    echo "  3. Cabo USB não é de dados (apenas carga)"
    echo "  4. Arduino Nano com problema"
    echo ""
    echo "Tente:"
    echo "  - Usar outro cabo USB"
    echo "  - Conectar em outra porta USB"
    echo "  - Verificar se o LED do Nano acende"
elif [ "$PORTA_ANTES" != "$PORTA_DEPOIS" ]; then
    PORTA_NOVA=$(comm -13 <(echo "$PORTA_ANTES" | sort) <(echo "$PORTA_DEPOIS" | sort) | head -1)
    if [ -n "$PORTA_NOVA" ]; then
        echo "✅ Arduino Nano encontrado!"
        echo "   Porta: $PORTA_NOVA"
        echo ""
        echo "Para fazer upload, use:"
        echo "  pio run -e test_oled_nano -t upload --upload-port $PORTA_NOVA"
        echo ""
        echo "⚠️  IMPORTANTE: Quando aparecer 'Uploading...',"
        echo "   pressione RESET do Nano rapidamente!"
    else
        echo "⚠️  Porta mudou, mas não foi possível identificar qual"
    fi
else
    echo "⚠️  Nenhuma nova porta detectada"
    echo ""
    echo "Portas encontradas:"
    if [ -n "$PORTA_DEPOIS" ]; then
        echo "$PORTA_DEPOIS"
    else
        echo "  (nenhuma)"
    fi
    echo ""
    echo "O Arduino Nano pode já estar conectado, ou:"
    echo "  - Não está sendo detectado pelo sistema"
    echo "  - Precisa de driver USB"
fi

echo ""
echo "Listando todas as portas disponíveis:"
pio device list 2>&1 | grep -E "^/dev/tty" | head -5

