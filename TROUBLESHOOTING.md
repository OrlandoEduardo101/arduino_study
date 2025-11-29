# Troubleshooting - Mouse Jiggler

## Problema: Botão pressionado mas mouse não se move

### ✅ Melhorias Adicionadas

1. **LED indicador**: O LED do Pro Micro acende quando o jiggler está ATIVO
2. **Movimento de confirmação**: Quando você ativa, o mouse move 5 pixels para confirmar
3. **Feedback visual**: LED ligado = ativo, LED desligado = inativo

### 🔍 Verificações

#### 1. Verificar o LED
- **LED desligado**: Jiggler está DESATIVADO (normal ao iniciar)
- **LED ligado**: Jiggler está ATIVO
- **Ao pressionar botão**: LED deve ligar/desligar

#### 2. Verificar conexão do botão
```
Pro Micro          Botão
--------          ------
Pino 2  --------  Terminal 1
                   |
GND     --------  Terminal 2
```

**Teste rápido**: Com o Pro Micro conectado, toque o pino 2 diretamente no GND. O LED deve ligar/desligar.

#### 3. Verificar se o movimento está acontecendo
- O movimento é **muito sutil**: 1 pixel a cada 30 segundos
- Para **teste**, você pode reduzir o intervalo no código:
  ```cpp
  const unsigned long MOVEMENT_INTERVAL = 5000; // 5 segundos para teste
  ```

#### 4. Verificar no Mac
- Vá em **Preferências do Sistema** > **Segurança e Privacidade**
- Verifique se há alguma permissão bloqueada para dispositivos USB
- Alguns Macs podem precisar de permissão explícita para dispositivos HID

### 🛠️ Teste Rápido

1. **Conecte o Pro Micro**
2. **Observe o LED**: Deve estar desligado inicialmente
3. **Pressione o botão**: LED deve ligar
4. **Aguarde 30 segundos**: O mouse deve se mover levemente
5. **Pressione o botão novamente**: LED deve desligar

### 📝 Código de Teste (Movimento Mais Visível)

Se quiser testar com movimento mais visível, altere no código:

```cpp
// No loop(), dentro do if (jigglerActive):
Mouse.move(5, 0);   // Move 5 pixels (mais visível)
delay(10);
Mouse.move(-5, 0);  // Volta
```

### ⚠️ Problemas Comuns

1. **Botão não funciona**
   - Verifique se está conectado entre pino 2 e GND
   - Teste tocando o pino 2 diretamente no GND
   - Verifique se o botão não está com defeito

2. **LED não acende**
   - O Pro Micro pode não ter LED built-in visível
   - Conecte um LED externo no pino 13 com resistor 220Ω

3. **Mouse não se move**
   - Verifique se o LED está ligado (jiggler ativo)
   - Aguarde 30 segundos (o movimento é muito sutil)
   - Tente reduzir o intervalo para teste

4. **Mac não reconhece**
   - Alguns Macs precisam de driver adicional
   - Verifique em "Sobre este Mac" > "Relatório do Sistema" > "USB"
   - O dispositivo deve aparecer como "SparkFun Pro Micro" ou "Arduino Leonardo"

