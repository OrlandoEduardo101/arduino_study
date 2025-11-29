# Por que não dá para usar Try-Catch no Arduino?

## O Problema Técnico

### 1. **Arduino não suporta exceções por padrão**
- Arduino usa C++ mas com configurações mínimas
- Exceções (try-catch) consomem muita memória
- A maioria dos projetos Arduino desabilita exceções
- Mesmo se habilitar, não resolve o problema real

### 2. **O problema não é uma exceção - é um TRAVAMENTO de hardware**
- Quando o I2C trava, ele trava o **hardware**, não o software
- O `u8g2.sendBuffer()` fica esperando **indefinidamente** por um ACK do display
- Não é um erro que lança exceção - é uma **espera infinita**
- O código fica preso em uma função da biblioteca esperando resposta

### 3. **Try-Catch não funciona para travamentos de hardware**
```cpp
try {
  u8g2.sendBuffer(); // Esta função pode travar AQUI
} catch (...) {
  // Este código NUNCA será executado se u8g2.sendBuffer() travar
  // Porque o travamento é no hardware, não uma exceção
}
```

## O que realmente acontece

### Fluxo normal (funcionando):
```
u8g2.sendBuffer() 
  → Envia dados via I2C
  → Display responde com ACK
  → Função retorna (sucesso)
```

### Fluxo travado (problema):
```
u8g2.sendBuffer()
  → Envia dados via I2C
  → Display NÃO responde (sinal flutuando, sem pull-ups)
  → Função ESPERA indefinidamente por ACK
  → Código TRAVA aqui - nunca retorna
  → Try-catch nunca é executado
```

## Soluções Possíveis

### 1. **Timeout Manual (o que tentamos)**
- Verificar tempo antes e depois
- Se demorar muito, considerar que travou
- **Problema:** Se a função não retornar, nunca chegamos ao "depois"

### 2. **Watchdog Timer**
- Hardware que reseta o Arduino se travar
- **Problema:** Reseta tudo, não apenas desabilita o display

### 3. **Interrupção de Timer**
- Usar timer para forçar timeout
- **Problema:** Complexo e pode não funcionar se I2C travar o hardware

### 4. **Verificação prévia do I2C**
- Verificar se o display responde ANTES de tentar usar
- Se não responder, não tenta inicializar
- **Melhor abordagem!**

## Solução: Verificação Prévia + Timeout Agressivo

Vou implementar uma solução que:
1. Verifica se o display responde ANTES de inicializar
2. Usa timeouts muito curtos
3. Se qualquer coisa demorar, desabilita o display
4. Continua o código normalmente

