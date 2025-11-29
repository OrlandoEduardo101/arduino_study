#!/bin/bash
# Solução mais agressiva para o problema do brltty

echo "=========================================="
echo "  Solução Agressiva: brltty/CH340"
echo "=========================================="
echo ""

# Para o serviço brltty temporariamente
echo "Parando serviço brltty..."
sudo systemctl stop brltty 2>/dev/null
if [ $? -eq 0 ]; then
    echo "✅ Serviço brltty parado"
else
    echo "⚠️  Serviço brltty não estava rodando ou não existe"
fi

# Remove módulo brltty se estiver carregado
echo ""
echo "Removendo módulo brltty..."
sudo modprobe -r brltty 2>/dev/null
if [ $? -eq 0 ]; then
    echo "✅ Módulo brltty removido"
else
    echo "⚠️  Módulo brltty não estava carregado"
fi

# Recarrega driver ch341
echo ""
echo "Recarregando driver CH341..."
sudo modprobe -r ch341 2>/dev/null
sleep 1
sudo modprobe ch341
if [ $? -eq 0 ]; then
    echo "✅ Driver CH341 recarregado"
else
    echo "❌ Erro ao recarregar driver CH341"
    exit 1
fi

echo ""
echo "=========================================="
echo "  PRÓXIMOS PASSOS"
echo "=========================================="
echo ""
echo "1. DESCONECTE o Arduino Nano do USB AGORA"
echo "2. Aguarde 3 segundos"
echo "3. RECONECTE o Arduino Nano"
echo "4. Aguarde 3 segundos"
echo "5. Execute: ls /dev/ttyUSB*"
echo "6. Se aparecer /dev/ttyUSB0, execute: ./upload_nano_ch340.sh"
echo ""
echo "⚠️  NOTA: O brltty foi parado temporariamente."
echo "   Se você precisar do brltty, reinicie o serviço:"
echo "   sudo systemctl start brltty"
echo ""

