# Arduino Mouse Jiggler - Guia de Implementação

## ⚠️ IMPORTANTE: Limitação do Arduino Nano ATmega328

O **Arduino Nano com ATmega328P** **NÃO possui suporte USB HID nativo**. Isso significa que ele não pode emular um mouse USB diretamente usando a biblioteca `Mouse.h` padrão.

## Soluções Possíveis

### Opção 1: Usar Arduino com ATmega32U4 (RECOMENDADO) ✅

Placas compatíveis que funcionam **diretamente** com este código:
- **Arduino Leonardo**
- **Arduino Micro** 
- **Arduino Pro Micro**
- **SparkFun Pro Micro**

Essas placas têm suporte USB HID nativo e o código funcionará sem modificações.

**Para usar:**
```bash
# Se você tiver Leonardo:
pio run -e leonardo -t upload

# Se você tiver Micro:
pio run -e micro -t upload

# Se você tiver Pro Micro:
pio run -e promicro16 -t upload
```

### Opção 2: Modificar Arduino Nano (AVANÇADO) ⚠️

Para fazer funcionar no Arduino Nano, você precisaria:
1. Instalar bootloader modificado (ex: HoodLoader2)
2. Usar biblioteca HID-Project
3. Componentes adicionais podem ser necessários

**Esta opção é complexa e não recomendada para iniciantes.**

## Como Funciona o Código

O código move o cursor do mouse **1 pixel** a cada **30 segundos** e depois retorna à posição original. Isso mantém o sistema ativo sem mover o cursor visivelmente.

### ⚡ Controle por Botão

O jiggler **NÃO inicia automaticamente** - você precisa pressionar um botão para ativá-lo/desativá-lo.

**Conexão do Botão:**
- Conecte um botão entre o **pino 2** do Arduino e **GND**
- O código usa pull-up interno, então não precisa de resistor externo
- Pressione o botão para **ativar/desativar** o jiggler

**Comportamento:**
- Estado inicial: **DESATIVADO** (seguro para upload)
- Pressione o botão uma vez: **ATIVA** o jiggler
- Pressione novamente: **DESATIVA** o jiggler
- E assim por diante...

### Ajustes Possíveis

No arquivo `src/main.cpp`, você pode modificar:

- **Pino do botão**: Altere `BUTTON_PIN` se quiser usar outro pino
  ```cpp
  const int BUTTON_PIN = 2; // Pino 2 (pode usar 3, 4, 5, etc.)
  ```

- **Intervalo entre movimentos**: Altere `MOVEMENT_INTERVAL` (em milissegundos)
  ```cpp
  const unsigned long MOVEMENT_INTERVAL = 30000; // 30 segundos
  ```

- **Tamanho do movimento**: Altere os valores em `Mouse.move()`
  ```cpp
  Mouse.move(1, 0);  // Move 1 pixel para direita
  Mouse.move(-1, 0); // Move 1 pixel para esquerda
  ```

## Compilação e Upload

```bash
# Compilar
pio run

# Fazer upload (ajuste o ambiente conforme sua placa)
pio run -e leonardo -t upload
```

## Notas de Segurança

- Alguns sistemas podem exigir permissões para dispositivos HID
- Em Linux, pode ser necessário adicionar seu usuário ao grupo `input`
- Use com responsabilidade - não use em computadores de outras pessoas sem permissão

