# Configurar Arduino Nano com CH340C no Linux

O Arduino Nano com chip CH340C precisa do driver correto no Linux.

## 🔍 Verificar se o Driver Está Carregado

Execute:
```bash
lsmod | grep ch34
```

Se aparecer algo como `ch341` ou `ch34x`, o driver está carregado.

## 📦 Instalar Driver CH340 (se necessário)

### Ubuntu/Debian/Pop!_OS:

```bash
# Atualizar sistema
sudo apt update

# Instalar driver CH340
sudo apt install -y ch341-dkms

# Ou, se não funcionar, tente:
sudo modprobe ch341
```

### Se o driver não estiver disponível:

1. **Verificar se o módulo existe:**
   ```bash
   modinfo ch341
   ```

2. **Carregar manualmente:**
   ```bash
   sudo modprobe ch341
   ```

3. **Tornar permanente:**
   ```bash
   echo "ch341" | sudo tee -a /etc/modules-load.d/ch341.conf
   ```

## 🔌 Verificar se o Dispositivo Está Conectado

### Método 1: lsusb

```bash
lsusb
```

Procure por algo como:
```
Bus 001 Device 005: ID 1a86:7523 QinHeng Electronics CH340 serial converter
```

### Método 2: dmesg

Conecte o Arduino Nano e execute:
```bash
dmesg | tail -20
```

Procure por mensagens como:
```
ch341-uart ttyUSB0: ch341-uart converter now attached to ttyUSB0
```

### Método 3: Verificar Porta

```bash
ls -la /dev/ttyUSB* /dev/ttyACM* 2>/dev/null
```

O Arduino Nano com CH340 geralmente aparece como `/dev/ttyUSB0`.

## ⚙️ Ajustar Permissões

### Método 1: Temporário

```bash
sudo chmod 666 /dev/ttyUSB0
```

### Método 2: Adicionar ao Grupo dialout (Permanente)

```bash
sudo usermod -a -G dialout $USER
```

Depois, faça **logout e login novamente** (ou execute `newgrp dialout`).

### Método 3: Regras Udev (Recomendado)

Crie o arquivo `/etc/udev/rules.d/99-arduino-ch340.rules`:

```bash
sudo nano /etc/udev/rules.d/99-arduino-ch340.rules
```

Adicione:
```
SUBSYSTEM=="tty", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", MODE="0666", GROUP="dialout"
```

Recarregue as regras:
```bash
sudo udevadm control --reload-rules
sudo udevadm trigger
```

## 🚀 Fazer Upload

Depois de configurar tudo:

```bash
# 1. Verificar porta
ls /dev/ttyUSB*

# 2. Ajustar permissões (se necessário)
sudo chmod 666 /dev/ttyUSB0

# 3. Fazer upload
pio run -e test_oled_nano -t upload --upload-port /dev/ttyUSB0
```

**⚠️ IMPORTANTE:** Quando aparecer "Uploading...", pressione **RESET** do Arduino Nano rapidamente!

## ❌ Problemas Comuns

### "Permission denied"

**Solução:**
```bash
sudo chmod 666 /dev/ttyUSB0
```

Ou adicione seu usuário ao grupo `dialout`.

### Dispositivo não aparece

**Soluções:**
1. Verifique se o driver está carregado: `lsmod | grep ch34`
2. Carregue o driver: `sudo modprobe ch341`
3. Desconecte e reconecte o Arduino Nano
4. Verifique com `lsusb` se o dispositivo é detectado

### "stk500_recv(): programmer is not responding"

**Causa:** Porta errada ou timing do reset incorreto.

**Soluções:**
1. Verifique se a porta está correta: `ls /dev/ttyUSB*`
2. Pressione RESET **durante** o upload (não antes)
3. Tente outra porta USB do computador
4. Verifique se o cabo USB é de dados (não apenas de carga)

## 🔧 Script de Diagnóstico

Execute para verificar tudo:

```bash
#!/bin/bash
echo "=== Diagnóstico CH340 ==="
echo ""
echo "1. Driver carregado?"
lsmod | grep ch34 || echo "  ❌ Driver não encontrado - execute: sudo modprobe ch341"
echo ""
echo "2. Dispositivo USB detectado?"
lsusb | grep -i "ch340\|1a86" || echo "  ❌ Dispositivo não detectado - verifique conexão USB"
echo ""
echo "3. Porta serial disponível?"
ls /dev/ttyUSB* 2>/dev/null || echo "  ❌ Nenhuma porta /dev/ttyUSB* encontrada"
echo ""
echo "4. Permissões?"
if [ -f /dev/ttyUSB0 ]; then
    ls -l /dev/ttyUSB0
else
    echo "  ⚠️  /dev/ttyUSB0 não existe"
fi
```

## ✅ Quando Está Funcionando

Você saberá que está funcionando quando:
1. `lsusb` mostra o dispositivo CH340
2. `/dev/ttyUSB0` aparece quando conecta o Nano
3. O upload funciona (com reset manual)

