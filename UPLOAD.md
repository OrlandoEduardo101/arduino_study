clear
# Como Fazer Upload para o Pro Micro

## ⚠️ Problema de Permissão

O upload falhou porque você precisa de permissão para acessar a porta serial `/dev/ttyACM0`.

## Solução Permanente (RECOMENDADO)

Execute no terminal:

```bash
sudo usermod -a -G dialout $USER
```

Depois, faça **logout e login novamente** (ou execute `newgrp dialout`).

Após isso, você poderá fazer upload normalmente:

```bash
pio run -e promicro16 -t upload
```

## Solução Temporária (Alternativa)

Se você não quiser fazer logout agora, pode ajustar as permissões do dispositivo:

```bash
# Ajusta permissões do dispositivo
sudo chmod 666 /dev/ttyACM0

# Depois faz upload normalmente (sem sudo)
pio run -e promicro16 -t upload
```

Ou use o script que criei:

```bash
./upload.sh
```

**Nota:** As permissões voltam ao normal quando você desconecta/reconecta o dispositivo.

## Verificar se Funcionou

Após o upload, o Pro Micro será reconhecido como mouse USB. Você pode verificar:

1. **Linux:** `lsusb` deve mostrar o dispositivo HID
2. **Windows:** Aparecerá em "Dispositivos e Impressoras" como mouse
3. **Teste:** O cursor deve se mover levemente a cada 30 segundos

## Se o Upload Ainda Falhar

1. Verifique se o Pro Micro está conectado: `pio device list`
2. Pode ser necessário pressionar o botão RESET do Pro Micro no momento certo
3. Alguns Pro Micro precisam de um bootloader especial - tente manter o botão RESET pressionado durante o upload

