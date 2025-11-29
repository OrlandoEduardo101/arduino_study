# Teste do Botão - Pro Micro

## Problema: Botão não está funcionando

### ✅ Melhorias Adicionadas

1. **Debug via Serial**: Agora você pode ver o que está acontecendo
2. **LED externo opcional**: Pino 5 para LED externo
3. **Mensagens de debug**: Mostra o estado do botão a cada segundo

## Como Testar

### 1. Conectar ao Serial Monitor

No Mac, abra o Serial Monitor do PlatformIO ou use:

```bash
pio device monitor -e promicro16
```

Você verá mensagens como:
```
Mouse Jiggler iniciado. Pressione o botao no pino 2 para ativar.
Botao pino 2: HIGH (solto) | Jiggler: INATIVO
```

### 2. Testar o Botão

**Teste 1: Sem botão conectado**
- Toque o pino 2 diretamente no GND do Pro Micro
- No Serial Monitor, deve aparecer: `Botao pino 2: LOW (pressionado)`
- Se aparecer, o pino 2 está funcionando!

**Teste 2: Com botão conectado**
- Conecte o botão entre pino 2 e GND
- Pressione o botão
- Deve aparecer: `Jiggler ATIVADO!`
- O mouse deve se mover 10 pixels

### 3. Verificar Conexão do Botão

```
Pro Micro          Botão
--------          ------
Pino 2  --------  Terminal 1
                   |
GND     --------  Terminal 2
```

**IMPORTANTE**: 
- Não precisa de resistor
- O botão deve conectar pino 2 ao GND quando pressionado
- Verifique se o botão não está com defeito

### 4. Teste Alternativo - Sem Botão

Se o botão não funcionar, você pode modificar o código para ativar automaticamente:

No `src/main.cpp`, mude:
```cpp
jigglerActive = false; // linha 58
```
Para:
```cpp
jigglerActive = true; // Sempre ativo para teste
```

Isso fará o mouse se mover automaticamente a cada 30 segundos.

## O que Esperar

### Serial Monitor Mostra:
- Estado do botão (HIGH/LOW)
- Estado do jiggler (ATIVO/INATIVO)
- Quando o botão é pressionado
- Quando o movimento acontece

### Comportamento Esperado:
1. **Ao iniciar**: LED pisca 3 vezes, jiggler INATIVO
2. **Ao pressionar botão**: LED liga, jiggler ATIVA, mouse move 10 pixels
3. **A cada 30 segundos**: Mouse move 1 pixel (se ativo)
4. **Ao pressionar novamente**: LED desliga, jiggler DESATIVA

## Se Ainda Não Funcionar

1. **Teste outro pino**: Mude `BUTTON_PIN` de 2 para 3, 4, ou 5
2. **Teste sem botão**: Use um fio para conectar pino 2 ao GND
3. **Verifique o Serial**: Se não aparecer nada, o código pode não estar rodando
4. **Teste o mouse diretamente**: Ative sempre (`jigglerActive = true`) para ver se o mouse funciona

