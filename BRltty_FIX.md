# Problema: brltty "roubando" o CH340

## 🔍 O Problema

O `brltty` (driver para leitores de tela Braille) está capturando o dispositivo CH340 antes do driver ch341 conseguir usá-lo.

Você pode ver isso nos logs:
```
usb 1-1.1: usbfs: interface 0 claimed by ch341 while 'brltty' sets config #1
ch341-uart ttyUSB0: ch341-uart converter now disconnected from ttyUSB0
```

## ✅ Solução: Desabilitar brltty para CH340

### Método 1: Regra Udev (Recomendado)

Execute o script:
```bash
./fix_brltty_ch340.sh
```

Isso cria uma regra udev que faz o brltty ignorar dispositivos CH340.

Depois:
1. Desconecte o Arduino Nano
2. Reconecte o Arduino Nano
3. Aguarde alguns segundos
4. Verifique: `ls /dev/ttyUSB*`
5. Deve aparecer `/dev/ttyUSB0`!

### Método 2: Desabilitar brltty Completamente (Alternativa)

Se você não usa leitores de tela Braille:

```bash
# Desabilitar serviço brltty
sudo systemctl stop brltty
sudo systemctl disable brltty

# Ou remover (se não precisar)
sudo apt remove brltty
```

**⚠️ ATENÇÃO:** Só faça isso se você **não precisa** de leitores de tela Braille!

### Método 3: Blacklist brltty para CH340

Crie o arquivo `/etc/modprobe.d/blacklist-brltty-ch340.conf`:

```bash
sudo nano /etc/modprobe.d/blacklist-brltty-ch340.conf
```

Adicione:
```
# Desabilita brltty para CH340
blacklist brltty
```

Mas isso pode afetar outros dispositivos Braille.

## 🚀 Depois de Corrigir

1. **Desconecte e reconecte o Arduino Nano**
2. **Verifique se a porta foi criada:**
   ```bash
   ls /dev/ttyUSB*
   ```
3. **Faça upload:**
   ```bash
   ./upload_nano_ch340.sh
   ```

## ✅ Verificar se Funcionou

Execute:
```bash
ls /dev/ttyUSB*
```

Se aparecer `/dev/ttyUSB0`, está funcionando! 🎉

## 📝 Nota

A regra udev criada pelo script faz o brltty ignorar **apenas** dispositivos CH340 (ID 1a86:7523), então outros dispositivos Braille continuarão funcionando normalmente.

