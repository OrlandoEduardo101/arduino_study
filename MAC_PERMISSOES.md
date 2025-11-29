# Permissões no Mac - Mouse Jiggler

## Problema: Mouse não se move mesmo com jiggler ativo

### ✅ Ajustes Feitos no Código

1. **Intervalo reduzido**: 5 segundos (em vez de 30) para teste
2. **Movimento aumentado**: 3 pixels (em vez de 1) para ser mais visível
3. **Mais debug**: Mensagens detalhadas no Serial Monitor

### 🔍 Verificações no Mac

#### 1. Permissões de Acessibilidade

O Mac pode estar bloqueando o movimento do mouse. Verifique:

1. Vá em **Preferências do Sistema** > **Segurança e Privacidade**
2. Aba **Privacidade**
3. Selecione **Acessibilidade** (lado esquerdo)
4. Verifique se há algum bloqueio ou se precisa adicionar permissão

#### 2. Verificar no Serial Monitor

Após fazer upload, você deve ver:
```
Jiggler ATIVADO!
Movimento de confirmacao executado!
Executando movimento... (intervalo: 5000ms)
Mouse.move(3, 0) executado
Mouse.move(-3, 0) executado
Movimento completo executado!
```

**Se você NÃO vê essas mensagens**, o movimento não está sendo executado.

**Se você VÊ essas mensagens mas o mouse não move**, é problema de permissão no Mac.

#### 3. Teste Manual

Tente mover o mouse manualmente via código de teste:

No `src/main.cpp`, adicione no `setup()` após `Mouse.begin()`:
```cpp
// Teste manual
delay(2000);
Mouse.move(50, 0);  // Move 50 pixels
delay(1000);
Mouse.move(-50, 0); // Volta
```

Se isso não funcionar, é problema de permissão no Mac.

### 🛠️ Solução: Permissões no Mac

1. **Desconecte o Pro Micro**
2. Vá em **Preferências do Sistema** > **Segurança e Privacidade** > **Privacidade** > **Acessibilidade**
3. Clique no **cadeado** e digite sua senha
4. **Conecte o Pro Micro novamente**
5. O Mac pode pedir permissão - **aceite**
6. Se não pedir, tente adicionar manualmente (pode aparecer como "Arduino" ou "USB Device")

### 📝 Teste Rápido

1. Faça upload do código atualizado
2. Abra Serial Monitor
3. Ative o jiggler (pressione botão)
4. **Aguarde 5 segundos** (não 30!)
5. Você deve ver as mensagens de movimento
6. O mouse deve se mover **3 pixels** a cada 5 segundos

### ⚠️ Se Ainda Não Funcionar

Pode ser que o Mac não reconheça o Pro Micro como dispositivo HID válido. Nesse caso:

1. Verifique se aparece em **Sobre este Mac** > **Relatório do Sistema** > **USB**
2. Deve aparecer como "SparkFun Pro Micro" ou similar
3. Se não aparecer, pode ser problema de driver

### 🔄 Voltar ao Normal

Depois de testar, mude no código:
```cpp
const unsigned long MOVEMENT_INTERVAL = 30000; // 30 segundos
```
E:
```cpp
Mouse.move(1, 0);  // 1 pixel
Mouse.move(-1, 0);
```

