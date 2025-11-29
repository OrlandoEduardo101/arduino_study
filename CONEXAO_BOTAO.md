# Como Conectar o Botão

## Conexão Simples

```
Pro Micro          Botão
--------          ------
Pino 2  --------  Terminal 1
                   |
GND     --------  Terminal 2
```

## Explicação

- **Pino 2** → Um terminal do botão
- **GND** → Outro terminal do botão
- **Não precisa de resistor** - o código usa pull-up interno

## Como Funciona

1. **Estado inicial:** Jiggler **DESATIVADO** (seguro!)
2. **Pressione o botão:** Ativa o jiggler
3. **Pressione novamente:** Desativa o jiggler
4. **E assim por diante...**

## Teste

Após fazer o upload:
1. O mouse **NÃO** vai se mover automaticamente ✅
2. Pressione o botão para ativar
3. O cursor começará a se mover levemente a cada 30 segundos
4. Pressione o botão novamente para desativar

## Mudar o Pino do Botão

Se quiser usar outro pino (ex: pino 3), edite `src/main.cpp`:

```cpp
const int BUTTON_PIN = 3; // Mude de 2 para 3 (ou outro pino)
```

