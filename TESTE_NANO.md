# Como Fazer Upload no Arduino Nano

O Arduino Nano precisa de um processo especial para fazer upload.

## 🔍 Passo 1: Identificar a Porta Correta

Execute:
```bash
pio device list
```

Você deve ver algo como:
```
/dev/ttyUSB0
-----------
Hardware ID: USB VID:PID=2341:0043 SER=...
Description: USB2.0-Serial
```

A porta geralmente é `/dev/ttyUSB0` ou `/dev/ttyACM0`.

## 🔄 Passo 2: Reset Manual (Método Mais Confiável)

O Arduino Nano precisa ser resetado **durante** o upload:

### Método A: Reset Durante Upload (Recomendado)

1. **Execute o upload:**
   ```bash
   pio run -e test_oled_nano -t upload --upload-port /dev/ttyUSB0
   ```
   (Substitua `/dev/ttyUSB0` pela porta do seu Nano)

2. **Quando aparecer "Uploading..." ou "Connecting...":**
   - Pressione o botão **RESET** do Arduino Nano **RAPIDAMENTE**
   - O timing é crítico - você tem apenas alguns segundos

3. **O upload deve continuar e funcionar!**

### Método B: Reset Antes do Upload

1. **Pressione o botão RESET do Arduino Nano**

2. **IMEDIATAMENTE após soltar o RESET, execute:**
   ```bash
   pio run -e test_oled_nano -t upload --upload-port /dev/ttyUSB0
   ```

## ⚙️ Passo 3: Ajustar Permissões (se necessário)

Se der erro de permissão:
```bash
sudo chmod 666 /dev/ttyUSB0
```

Ou adicione seu usuário ao grupo `dialout`:
```bash
sudo usermod -a -G dialout $USER
# Depois, faça logout e login novamente
```

## 🎯 Exemplo Completo

```bash
# 1. Identificar porta
pio device list

# 2. Ajustar permissões (se necessário)
sudo chmod 666 /dev/ttyUSB0

# 3. Fazer upload com reset manual
pio run -e test_oled_nano -t upload --upload-port /dev/ttyUSB0
# Quando aparecer "Uploading...", pressione RESET rapidamente!
```

## ❌ Problemas Comuns

### "stk500_recv(): programmer is not responding"

**Causa:** Porta errada ou timing do reset incorreto.

**Soluções:**
1. Verifique se a porta está correta: `pio device list`
2. Tente resetar **durante** o upload (não antes)
3. Tente outra porta USB do computador
4. Verifique se o cabo USB é de dados (não apenas de carga)

### "Permission denied"

**Solução:**
```bash
sudo chmod 666 /dev/ttyUSB0
```

Ou instale regras udev permanentes.

### Porta não aparece

**Soluções:**
1. Desconecte e reconecte o Arduino Nano
2. Aguarde alguns segundos
3. Verifique se o cabo USB está funcionando
4. Tente outro cabo USB

## 💡 Dica: Script Automático

Crie um script que facilita o processo:

```bash
#!/bin/bash
PORT="/dev/ttyUSB0"  # Ajuste conforme sua porta

echo "Pressione RESET do Nano AGORA e depois ENTER..."
read

echo "Fazendo upload em 1 segundo..."
sleep 1

sudo chmod 666 "$PORT" 2>/dev/null
pio run -e test_oled_nano -t upload --upload-port "$PORT"
```

## ✅ Quando Funciona

Você saberá que funcionou quando ver:
```
Uploading .pio/build/test_oled_nano/firmware.hex
avrdude: AVR device initialized and ready to accept instructions
...
avrdude: verifying ...
avrdude: verification OK, ...
```

E depois pode abrir o Serial Monitor:
```bash
pio device monitor -e test_oled_nano
```

