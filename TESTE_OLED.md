# Como Testar o Display OLED 96x16

Este guia explica como testar o display OLED isoladamente, antes de integrá-lo ao mouse jiggler.

## 📋 O Que Este Teste Faz

O código `test_oled.cpp` faz o seguinte:

1. ✅ Inicializa o display OLED 96x16
2. ✅ Verifica se o display responde no endereço I2C 0x3C
3. ✅ Testa escrita no display
4. ✅ Mostra uma animação de contador
5. ✅ Envia logs detalhados para o Serial Monitor

## 🔌 Conexões

```
Display OLED          Pro Micro
------------          ---------
VCC (3.3V ou 5V)  --> VCC (5V) ou RAW (se 3.3V)
GND              --> GND
SDA              --> Pino 2
SCL              --> Pino 3
```

## ⚠️ IMPORTANTE: Pull-up Resistors

O display **pode funcionar sem pull-up resistors**, mas **não é confiável**:
- Pode funcionar inicialmente
- Pode travar depois de alguns minutos
- Pode não funcionar em alguns computadores

**Recomendado:** Conecte resistores de **4.7kΩ**:
- Um resistor entre **SDA (pino 2)** e **VCC**
- Outro resistor entre **SCL (pino 3)** e **VCC**

## 🚀 Como Fazer Upload

### Método 1: Usando PlatformIO (Recomendado)

```bash
# Compila e faz upload do teste do OLED
pio run -e test_oled -t upload

# Se der erro de permissão:
sudo pio run -e test_oled -t upload
```

Quando aparecer "Waiting for the new upload port...", pressione **RESET duas vezes rapidamente**.

### Método 2: Usando Script de Upload

```bash
# Primeiro, compile:
pio run -e test_oled

# Depois, faça upload manualmente ou use o script:
./upload.sh
```

## 📊 Verificar Resultados

### 1. Serial Monitor

Abra o Serial Monitor para ver os logs:

```bash
pio device monitor -e test_oled
```

Você deve ver:
```
=== Teste Display OLED 96x16 ===
Inicializando...
ETAPA 1: Resetando pinos I2C...
  OK - Pinos resetados (SDA=2, SCL=3)
ETAPA 2: Inicializando I2C...
  OK - I2C inicializado
ETAPA 3: Verificando se display responde...
  Tentando endereco I2C 0x3C... OK! (5ms)
  Display encontrado no endereco 0x3C
ETAPA 4: Inicializando biblioteca U8g2...
  OK - begin() levou 10ms
ETAPA 5: Testando escrita no display...
  OK - sendBuffer() levou 15ms

=== Display OLED FUNCIONANDO! ===
```

### 2. Display OLED

O display deve mostrar:
```
Teste OLED
96x16 OK!
```

Depois, mostra uma animação:
```
Teste OLED
Cont: 123
```

O contador aumenta a cada 500ms.

### 3. LED

- **LED pisca 3 vezes no início** = Iniciando
- **LED ligado** = Display funcionando ✅
- **LED pisca rapidamente** = Erro ❌

## ❌ Problemas Comuns

### Display não aparece nada

**Possíveis causas:**
1. Display não conectado corretamente
2. Falta pull-up resistors
3. Endereço I2C errado (tente 0x3D também)
4. Display quebrado

**Soluções:**
- Verifique todas as conexões
- Adicione pull-up resistors de 4.7kΩ
- Verifique se o display está recebendo energia (VCC)

### Serial mostra "TIMEOUT" ou "I2C travado"

**Causa:** Falta pull-up resistors ou I2C travado

**Soluções:**
1. **Desconecte tudo** (display e Pro Micro)
2. **Aguarde 10 segundos**
3. **Reconecte** com pull-up resistors
4. **Tente novamente**

### Display trava depois de alguns minutos

**Causa:** Falta pull-up resistors (problema clássico)

**Solução:** Adicione pull-up resistors de 4.7kΩ

### Serial mostra "Display não respondeu"

**Possíveis causas:**
1. Display desconectado
2. Endereço I2C errado
3. Display quebrado

**Soluções:**
- Verifique conexões SDA/SCL
- Tente endereço 0x3D (alguns displays usam este)
- Teste com outro display

## ✅ Se o Teste Funcionar

Se o display funcionar neste teste:

1. ✅ O hardware está OK
2. ✅ As conexões estão corretas
3. ✅ O código do display funciona

**Próximo passo:** Integre o display ao mouse jiggler descomentando o código no `main.cpp`.

## 🔄 Voltar ao Mouse Jiggler

Depois de testar, para voltar ao código do mouse jiggler:

```bash
pio run -e promicro16 -t upload
```

## 📝 Notas

- Este teste **não usa o mouse jiggler** - apenas testa o display
- O código é mais simples e focado apenas no display
- Os logs são mais detalhados para ajudar no diagnóstico
- Se funcionar aqui, funcionará no projeto principal

