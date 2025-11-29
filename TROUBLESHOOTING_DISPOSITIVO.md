# Troubleshooting - Pro Micro Não Detectado

## Problema: Pro Micro não aparece ao conectar

### Verificações Básicas

1. **Verifique se está conectado:**
   ```bash
   lsusb
   ```
   Procure por "Arduino", "SparkFun", ou "2341" (VID do Arduino)

2. **Verifique portas seriais:**
   ```bash
   ls -la /dev/ttyACM* /dev/ttyUSB*
   ```

3. **Verifique com PlatformIO:**
   ```bash
   pio device list
   ```

## Possíveis Causas e Soluções

### 1. Pro Micro não está conectado
- **Solução:** Conecte o cabo USB ao computador
- Verifique se o LED do Pro Micro acende

### 2. Pro Micro em modo de bootloader
- **Sintoma:** LED piscando ou comportamento estranho
- **Solução:** 
  - Pressione o botão RESET duas vezes rapidamente
  - Ou mantenha RESET pressionado enquanto conecta o USB
  - Aguarde alguns segundos

### 3. Driver não instalado (Linux geralmente não precisa)
- **Linux:** Geralmente funciona automaticamente
- **Windows:** Pode precisar de driver CH340 ou similar

### 4. Cabo USB com problema
- **Solução:** Tente outro cabo USB
- Alguns cabos são apenas para carregar (não transmitem dados)

### 5. Porta USB com problema
- **Solução:** Tente outra porta USB
- Prefira portas USB 2.0 (mais compatíveis)

### 6. Pro Micro travado
- **Sintoma:** LED aceso mas não responde
- **Solução:**
  1. Desconecte o USB
  2. Aguarde 10 segundos
  3. Reconecte
  4. Pressione RESET duas vezes rapidamente

## Como Forçar Modo de Bootloader

### Método 1: Reset Duplo
1. Pressione RESET uma vez
2. Imediatamente pressione RESET novamente
3. O Pro Micro entra em modo de bootloader por 8 segundos

### Método 2: Reset + GND
1. Conecte o USB
2. Pressione e segure RESET
3. Conecte GND ao RESET (ou use jumper)
4. Solte RESET
5. Faça upload imediatamente

## Verificar se Está Funcionando

Execute estes comandos em sequência:

```bash
# 1. Verifica se aparece no USB
lsusb | grep -i "arduino\|sparkfun\|2341"

# 2. Verifica portas seriais
ls -la /dev/ttyACM* /dev/ttyUSB* 2>/dev/null

# 3. Lista todos os dispositivos
pio device list

# 4. Tenta fazer upload (se aparecer)
pio run -e promicro16 -t upload
```

## Se Nada Funcionar

1. **Teste em outro computador** - verifica se é problema do hardware
2. **Teste outro cabo USB** - verifica se o cabo está OK
3. **Verifique se o Pro Micro está queimado** - cheiro de queimado, componentes soltos
4. **Tente outro Pro Micro** - se tiver disponível

## Dica: Monitorar em Tempo Real

Enquanto conecta o Pro Micro, execute:
```bash
watch -n 1 'ls -la /dev/ttyACM* /dev/ttyUSB* 2>/dev/null || echo "Nenhum dispositivo"'
```

Isso mostra se o dispositivo aparece quando você conecta.

