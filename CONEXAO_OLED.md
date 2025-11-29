# Como Conectar o Display OLED

## Conexões I2C

O Pro Micro usa I2C para comunicação com o display OLED. As conexões são:

```
Display OLED          Pro Micro
------------          ---------
VCC (3.3V ou 5V)  --> VCC (5V) ou RAW (se 3.3V)
GND              --> GND
SDA              --> Pino 2 (SDA)
SCL              --> Pino 3 (SCL)
```

## ⚠️ IMPORTANTE: Pino do Botão Mudou!

Como o pino 2 é usado para SDA (I2C), o botão foi movido para o **pino 4**.

**Nova conexão do botão:**
```
Pro Micro          Botão
--------          ------
Pino 4  --------  Terminal 1
                   |
GND     --------  Terminal 2
```

## O que o Display Mostra

O display OLED mostra:
1. **Título**: "Mouse Jiggler"
2. **Status**: ATIVO ou INATIVO
3. **Último movimento**: Tempo em segundos desde o último movimento
4. **Contador**: Total de movimentos executados

## Ajustes no Código

Se seu display for **128x32** (em vez de 128x64), altere no código:

```cpp
// De:
U8G2_SSD1306_128X64_NONAME_F_HW_I2C u8g2(U8G2_R0, /* reset=*/ U8X8_PIN_NONE);

// Para:
U8G2_SSD1306_128X32_UNIVISION_F_HW_I2C u8g2(U8G2_R0, /* reset=*/ U8X8_PIN_NONE);
```

E ajuste as posições Y no `updateDisplay()`:
- Linha 1: Y = 12
- Linha 2: Y = 24
- (remova linhas 3 e 4 ou ajuste)

## Outros Modelos de Display

Se seu display for diferente (ex: SH1106), procure o construtor correto na documentação da U8g2:
https://github.com/olikraus/u8g2/wiki/u8g2setupcpp

## Teste

Após conectar:
1. Faça upload do código
2. O display deve mostrar "Mouse Jiggler" e "Inicializando..."
3. Depois mostra o status atual
4. Atualiza a cada 500ms

## Problemas Comuns

**Display não liga:**
- Verifique se VCC está conectado (5V ou 3.3V conforme seu display)
- Verifique se GND está conectado

**Display não mostra nada:**
- Verifique se SDA e SCL estão nos pinos corretos (2 e 3)
- Alguns displays precisam de pull-up resistors (4.7kΩ) em SDA e SCL
- Tente inverter SDA e SCL

**Display mostra lixo:**
- Pode ser problema de endereço I2C
- Verifique se o modelo do display está correto no código

