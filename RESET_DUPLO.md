# Como Fazer Reset Duplo no Pro Micro

O Pro Micro precisa entrar no modo bootloader manualmente durante o upload. Este processo é chamado de **"Reset Duplo"**.

## 🔄 Processo de Reset Duplo

### Passo a Passo:

1. **Execute o comando de upload:**
   ```bash
   pio run -e test_oled -t upload
   ```

2. **Aguarde até ver esta mensagem:**
   ```
   Waiting for the new upload port...
   ```

3. **IMEDIATAMENTE, pressione o botão RESET do Pro Micro DUAS VEZES rapidamente:**
   - Primeira vez: Pressiona e solta RESET
   - Segunda vez: Pressiona e solta RESET novamente (dentro de 1 segundo)

4. **O timing é crítico!** Você tem apenas alguns segundos após ver "Waiting for the new upload port..."

## ⚠️ Problemas Comuns

### "butterfly_recv(): programmer is not responding"

**Causa:** O Pro Micro não entrou no modo bootloader a tempo.

**Soluções:**

1. **Tente novamente com reset duplo mais rápido:**
   - Execute o upload novamente
   - Quando aparecer "Waiting for the new upload port..."
   - Pressione RESET duas vezes **MUITO RAPIDAMENTE** (dentro de meio segundo)

2. **Use o método alternativo:**
   - Conecte o Pro Micro
   - Pressione RESET duas vezes rapidamente
   - **IMEDIATAMENTE** execute:
     ```bash
     pio run -e test_oled -t upload
     ```

3. **Verifique se é o dispositivo correto:**
   - O sistema detectou `/dev/ttyS4`
   - Verifique se há outros dispositivos conectados:
     ```bash
     ls -la /dev/tty* | grep -E "ttyACM|ttyUSB|ttyS"
     ```
   - Se houver `/dev/ttyACM0` ou `/dev/ttyUSB0`, pode ser o Pro Micro correto

4. **Forçar porta específica:**
   Se você souber qual é a porta correta (ex: `/dev/ttyACM0`):
   ```bash
   pio run -e test_oled -t upload --upload-port /dev/ttyACM0
   ```

## 🎯 Método Alternativo (Mais Confiável)

1. **Desconecte o Pro Micro do USB**

2. **Execute o comando de upload:**
   ```bash
   pio run -e test_oled -t upload
   ```

3. **Quando aparecer "Looking for upload port...":**
   - Conecte o Pro Micro no USB
   - **IMEDIATAMENTE** pressione RESET duas vezes rapidamente

4. **O upload deve funcionar!**

## 🔍 Verificar Porta Correta

Para descobrir qual porta é o Pro Micro:

```bash
# Antes de conectar
ls /dev/tty* > antes.txt

# Conecte o Pro Micro
# Aguarde 2 segundos

# Depois de conectar
ls /dev/tty* > depois.txt

# Compare
diff antes.txt depois.txt
```

A porta que aparecer na diferença é o Pro Micro!

## 💡 Dica: Usar Script com Delay

Crie um script que dá tempo para você fazer o reset:

```bash
#!/bin/bash
echo "Conecte o Pro Micro AGORA e pressione ENTER..."
read
echo "Aguardando 2 segundos..."
sleep 2
echo "Pressione RESET duas vezes AGORA!"
sleep 1
pio run -e test_oled -t upload
```

## ✅ Quando Funciona

Você saberá que funcionou quando ver:
```
Uploading .pio/build/test_oled/firmware.hex
avrdude: AVR device initialized and ready to accept instructions
...
avrdude: verifying ...
avrdude: verification OK, ...
```

## ❌ Se Continuar Não Funcionando

1. **Tente outro cabo USB** (alguns cabos são apenas de dados, não de carga)
2. **Tente outra porta USB** do computador
3. **Verifique se o Pro Micro está funcionando** (teste com outro código simples)
4. **Tente no Windows/Mac** (às vezes o Linux tem mais problemas com timing)
