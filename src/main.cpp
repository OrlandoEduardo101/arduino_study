/*
 * Arduino Mouse Jiggler
 * 
 * IMPORTANTE: O Arduino Nano ATmega328 padrão NÃO tem suporte USB HID nativo.
 * 
 * Para este código funcionar, você precisa de uma das seguintes opções:
 * 1. Arduino Leonardo, Micro ou Pro Micro (com ATmega32U4) - RECOMENDADO
 * 2. Arduino Nano com bootloader modificado e biblioteca HID-Project
 * 
 * Este código faz o Arduino ser reconhecido como mouse USB
 * e move o cursor levemente periodicamente para evitar que
 * o computador desligue a tela ou entre em modo de suspensão.
 */

#include <Arduino.h>
#include <Mouse.h>
#include <U8g2lib.h>

#ifdef U8X8_HAVE_HW_I2C
#include <Wire.h>
#endif

// Pino do botão (conecte um botão entre este pino e GND)
// Use pull-up interno, então botão pressionado = LOW
// NOTA: Se usar display OLED, o pino 2 é SDA - mude o botão para outro pino (ex: 4, 5, 6)
const int BUTTON_PIN = 4; // Mudei para 4 porque 2 é SDA do I2C

// Display OLED I2C 96x16 (0.69" EastRising)
// Construtor para SSD1306 96x16 pixels
U8G2_SSD1306_96X16_ER_F_HW_I2C u8g2(U8G2_R0, /* reset=*/ U8X8_PIN_NONE);

// Pino do LED (use um LED externo ou pino 5 que é seguro)
// Se não tiver LED externo, pode comentar as linhas do LED
const int LED_PIN = 5; // Pino 5 - use LED externo com resistor 220Ω
// Alternativa: pino 1 (TX - LED verde) mas não pode usar Serial

// Intervalo entre movimentos (em milissegundos)
// 30000 = 30 segundos (padrão)
// Para teste, use 5000 (5 segundos)
const unsigned long MOVEMENT_INTERVAL = 1000; // 1 segundos (padrão)

// Último tempo em que o mouse foi movido
unsigned long lastMovement = 0;

// Estado do jiggler (ativo/inativo)
bool jigglerActive = false;

// Variáveis para movimento aleatório
int lastX = 0, lastY = 0; // Última posição do movimento

// Contador de movimentos
unsigned long movementCount = 0;

// Última atualização do display
unsigned long lastDisplayUpdate = 0;
const unsigned long DISPLAY_UPDATE_INTERVAL = 2000; // Atualiza display a cada 2 segundos (reduzido para evitar travamentos)

// ============================================================================
// CONFIGURAÇÃO DO DISPLAY OLED
// ============================================================================
// Mude para true quando tiver pull-up resistors (4.7kΩ) conectados
// entre SDA-VCC e SCL-VCC. Sem os resistors, o I2C pode travar.
const bool ENABLE_DISPLAY = true; // HABILITADO - usando código simples que funcionou no teste

// Flag para indicar se o display está funcionando
bool displayWorking = false;

// Variáveis para debounce do botão
int lastButtonState = HIGH;
int buttonState = HIGH; // Estado estável do botão
unsigned long lastDebounceTime = 0;
const unsigned long DEBOUNCE_DELAY = 100; // 100ms de debounce (aumentado para evitar falsos positivos)
unsigned long lastButtonPress = 0; // Última vez que o botão foi pressionado
const unsigned long BUTTON_COOLDOWN = 500; // 500ms de cooldown entre pressionadas

// Função para atualizar o display OLED (com proteção robusta contra travamentos)
void updateDisplay() {
  if (!displayWorking) return; // Não tenta atualizar se display não está funcionando
  
  // Timeout de segurança: se a atualização demorar mais de 200ms, cancela e desabilita display
  unsigned long updateStart = millis();
  
  // Tenta limpar o buffer (com timeout)
  u8g2.clearBuffer();
  if (millis() - updateStart > 200) {
    displayWorking = false; // Desabilita display se travar
    return;
  }
  
  // Configura fonte pequena (96x16 tem pouco espaço - apenas 16 pixels de altura)
  u8g2.setFont(u8g2_font_6x10_tr); // Fonte menor para caber no display 96x16
  if (millis() - updateStart > 200) {
    displayWorking = false;
    return;
  }
  
  // Linha 1: Título e Status (compacto)
  char statusLine[20];
  if (jigglerActive) {
    snprintf(statusLine, sizeof(statusLine), "Jiggler: ON");
  } else {
    snprintf(statusLine, sizeof(statusLine), "Jiggler: OFF");
  }
  u8g2.drawStr(0, 10, statusLine);
  if (millis() - updateStart > 200) {
    displayWorking = false;
    return;
  }
  
  // Linha 2: Movimentos (compacto)
  char infoLine[20];
  if (jigglerActive) {
    unsigned long timeSinceLastMove = (millis() - lastMovement) / 1000;
    snprintf(infoLine, sizeof(infoLine), "M:%lu T:%lus", movementCount, timeSinceLastMove);
  } else {
    snprintf(infoLine, sizeof(infoLine), "M:%lu", movementCount);
  }
  u8g2.drawStr(0, 16, infoLine);
  if (millis() - updateStart > 200) {
    displayWorking = false;
    return;
  }
  
  // Envia buffer (esta é a operação mais crítica - pode travar aqui)
  u8g2.sendBuffer();
  if (millis() - updateStart > 200) {
    displayWorking = false; // Se travar, desabilita display
    return;
  }
}

void setup() {
  // Inicializa Serial PRIMEIRO para debug (antes de qualquer coisa)
  Serial.begin(9600);
  delay(200); // Delay maior para garantir que Serial está pronto
  Serial.println("\n\n=== INICIANDO ARDUINO ===");
  Serial.println("Setup iniciado...");
  
  // Configura o LED PRIMEIRO (para feedback visual)
  Serial.println("Configurando LED...");
  pinMode(LED_PIN, OUTPUT);
  digitalWrite(LED_PIN, LOW);
  
  // Pisca o LED 5 vezes para indicar que iniciou (mais visível)
  Serial.println("Piscando LED...");
  for (int i = 0; i < 5; i++) {
    digitalWrite(LED_PIN, HIGH);
    delay(150);
    digitalWrite(LED_PIN, LOW);
    delay(150);
  }
  Serial.println("LED configurado");
  
  // Configura o pino do botão
  Serial.println("Configurando botao...");
  pinMode(BUTTON_PIN, INPUT_PULLUP);
  Serial.println("Botao configurado");
  
  // Inicializa a biblioteca Mouse (MAIS IMPORTANTE)
  Serial.println("Inicializando Mouse...");
  Mouse.begin();
  delay(100); // Delay reduzido
  Serial.println("Mouse inicializado");
  
  // Inicializa gerador de números aleatórios
  Serial.println("Inicializando random...");
  randomSeed(analogRead(0));
  Serial.println("Random inicializado");
  
  // Estado inicial: jiggler DESATIVADO
  jigglerActive = false;
  Serial.println("Estado inicial configurado");
  
  // Inicialização do Display OLED (usando código simples que funcionou no teste)
  if (ENABLE_DISPLAY) {
    Serial.println("\n=== Inicializando Display OLED ===");
    Serial.println("Inicializando...");
    
    // ETAPA 1: Reset dos pinos I2C (igual ao código de teste que funcionou)
    Serial.println("ETAPA 1: Resetando pinos I2C...");
    pinMode(2, INPUT); // SDA
    pinMode(3, INPUT); // SCL
    Serial.println("  OK - Pinos resetados (SDA=2, SCL=3) - Pro Micro");
    delay(10);
    
    // ETAPA 2: Inicializa I2C
    Serial.println("ETAPA 2: Inicializando I2C...");
    Wire.begin();
    delay(10);
    Serial.println("  OK - I2C inicializado");
    
    // ETAPA 3: Verifica se display responde (igual ao código de teste)
    Serial.println("ETAPA 3: Verificando se display responde...");
    Serial.print("  Tentando endereco I2C 0x3C... ");
    
    unsigned long scanStart = millis();
    Wire.beginTransmission(0x3C);
    byte error = Wire.endTransmission();
    unsigned long scanTime = millis() - scanStart;
    
    if (scanTime > 50) {
      Serial.print("TIMEOUT! (");
      Serial.print(scanTime);
      Serial.println("ms)");
      Serial.println("  ERRO: I2C travado ou display nao conectado");
      Serial.println("  Verifique:");
      Serial.println("    - Conexoes SDA/SCL");
      Serial.println("    - Pull-up resistors (4.7kΩ)");
      Serial.println("    - Alimentacao do display");
      displayWorking = false;
    } else if (error == 0) {
      Serial.print("OK! (");
      Serial.print(scanTime);
      Serial.println("ms)");
      Serial.println("  Display encontrado no endereco 0x3C");
      
      // ETAPA 4: Inicializa biblioteca U8g2 (igual ao código de teste)
      Serial.println("ETAPA 4: Inicializando biblioteca U8g2...");
      unsigned long initStart = millis();
      u8g2.begin();
      unsigned long initTime = millis() - initStart;
      
      if (initTime > 100) {
        Serial.print("  AVISO: begin() demorou ");
        Serial.print(initTime);
        Serial.println("ms (pode indicar problema)");
      } else {
        Serial.print("  OK - begin() levou ");
        Serial.print(initTime);
        Serial.println("ms");
      }
      
      // ETAPA 5: Teste de escrita (igual ao código de teste)
      Serial.println("ETAPA 5: Testando escrita no display...");
      u8g2.clearBuffer();
      u8g2.setFont(u8g2_font_6x10_tr);
      u8g2.drawStr(0, 10, "Mouse Jiggler");
      u8g2.drawStr(0, 16, "Pronto");
      
      unsigned long sendStart = millis();
      u8g2.sendBuffer();
      unsigned long sendTime = millis() - sendStart;
      
      if (sendTime > 100) {
        Serial.print("  AVISO: sendBuffer() demorou ");
        Serial.print(sendTime);
        Serial.println("ms (pode indicar problema)");
      } else {
        Serial.print("  OK - sendBuffer() levou ");
        Serial.print(sendTime);
        Serial.println("ms");
      }
      
      Serial.println("\n=== Display OLED FUNCIONANDO! ===");
      displayWorking = true;
    } else {
      Serial.print("ERRO: ");
      Serial.print(error);
      Serial.print(" (");
      Serial.print(scanTime);
      Serial.println("ms)");
      if (error == 2) {
        Serial.println("  Display nao respondeu (pode estar desconectado)");
      } else if (error == 3) {
        Serial.println("  Erro no barramento I2C");
      }
      Serial.println("  Verifique as conexoes e pull-up resistors");
      displayWorking = false;
    }
    
    if (!displayWorking) {
      Serial.println("=== Display OLED DESABILITADO ===");
      Serial.println("Mouse jiggler continuara funcionando sem display");
      pinMode(2, INPUT);
      pinMode(3, INPUT);
    }
  } else {
    // Display desabilitado
    displayWorking = false;
    Serial.println("\n=== Display OLED DESABILITADO ===");
    Serial.println("Mouse jiggler funcionando normalmente sem display");
    pinMode(2, INPUT);
    pinMode(3, INPUT);
  }
  
  Serial.println("");
  Serial.println("=== SETUP CONCLUIDO ===");
  Serial.println("Arduino pronto para uso!");
  Serial.println("");
  
  // Pisca LED mais uma vez para confirmar que terminou setup
  digitalWrite(LED_PIN, HIGH);
  delay(100);
  digitalWrite(LED_PIN, LOW);
  
  Serial.println("LED piscou - setup completo!");
}

void loop() {
  // Lê o estado do botão
  int reading = digitalRead(BUTTON_PIN);
  
  // Debug: mostra o estado do botão via Serial (comentado para reduzir ruído)
  // Descomente se quiser ver o debug
  /*
  static unsigned long lastDebugTime = 0;
  if (millis() - lastDebugTime > 5000) { // A cada 5 segundos (reduzido)
    Serial.print("Botao pino 2: ");
    Serial.print(reading == HIGH ? "HIGH (solto)" : "LOW (pressionado)");
    Serial.print(" | Jiggler: ");
    Serial.println(jigglerActive ? "ATIVO" : "INATIVO");
    lastDebugTime = millis();
  }
  */
  
  // Debounce: verifica se o estado mudou
  if (reading != lastButtonState) {
    lastDebounceTime = millis(); // Reset do timer quando detecta mudança
  }
  
  // Se passou o tempo de debounce, atualiza o estado estável
  if ((millis() - lastDebounceTime) > DEBOUNCE_DELAY) {
    // Se o estado estável mudou
    if (reading != buttonState) {
      buttonState = reading;
      
      // Se o botão foi pressionado (transição de HIGH para LOW)
      // E passou o tempo de cooldown desde a última pressão
      if (buttonState == LOW && (millis() - lastButtonPress) > BUTTON_COOLDOWN) {
        // Alterna o estado do jiggler
        jigglerActive = !jigglerActive;
        
        // Atualiza o tempo da última pressão
        lastButtonPress = millis();
        
        Serial.print("Jiggler ");
        Serial.println(jigglerActive ? "ATIVADO!" : "DESATIVADO!");
        
        // Atualiza o LED para indicar o estado
        digitalWrite(LED_PIN, jigglerActive ? HIGH : LOW);
        
        // Se ativou, faz um movimento inicial maior para confirmar
        if (jigglerActive) {
          delay(100);
          Mouse.move(50, 0);  // Move 10 pixels para confirmar (mais visível)
          delay(50);
          Mouse.move(-50, 0); // Volta
          lastMovement = millis(); // Reseta o timer
          Serial.println("Movimento de confirmacao executado!");
        }
      }
    }
  }
  
  lastButtonState = reading;
  
  // Atualiza o display periodicamente (só se estiver funcionando)
  if (displayWorking && (millis() - lastDisplayUpdate >= DISPLAY_UPDATE_INTERVAL)) {
    updateDisplay();
    lastDisplayUpdate = millis();
  }
  
  // Só move o mouse se o jiggler estiver ativo
  if (jigglerActive) {
    // LED RX fica ligado quando ativo
    digitalWrite(LED_PIN, HIGH);
    
    // Verifica se passou o intervalo definido
    if (millis() - lastMovement >= MOVEMENT_INTERVAL) {
      // Gera movimento aleatório (até 300 pixels em qualquer direção)
      int deltaX = random(-300, 301); // -300 a +300 pixels em X
      int deltaY = random(-300, 301); // -300 a +300 pixels em Y
      
      // Garante que pelo menos um eixo se move (não fica parado)
      if (deltaX == 0 && deltaY == 0) {
        deltaX = random(1, 301) * (random(2) ? 1 : -1); // Força movimento em X (1 a 300 pixels)
      }
      
      // Move o mouse de forma aleatória
      Mouse.move(deltaX, deltaY);
      
      // Atualiza a última posição
      lastX += deltaX;
      lastY += deltaY;
      
      // Pequeno delay para garantir que o movimento foi registrado
      delay(50);
      
      // Move de volta parcialmente (70% do movimento) para não acumular muito
      // Usa arredondamento: -deltaX * 7 / 10 (equivalente a 70%)
      int returnX = -(deltaX * 7) / 10;
      int returnY = -(deltaY * 7) / 10;
      
      // Se o retorno for 0, faz pelo menos 1 pixel para não ficar parado
      if (returnX == 0 && deltaX != 0) returnX = deltaX > 0 ? -1 : 1;
      if (returnY == 0 && deltaY != 0) returnY = deltaY > 0 ? -1 : 1;
      
      Mouse.move(returnX, returnY);
      
      // Atualiza a última posição
      lastX += returnX;
      lastY += returnY;
      
      // Atualiza o tempo do último movimento
      lastMovement = millis();
      
      // Incrementa contador de movimentos
      movementCount++;
      
      // Debug (comentado para não poluir o Serial - descomente se quiser ver)
      // Serial.print("Movimento: (");
      // Serial.print(deltaX);
      // Serial.print(", ");
      // Serial.print(deltaY);
      // Serial.println(")");
    }
  } else {
    // Garante que o LED está desligado quando inativo
    digitalWrite(LED_PIN, LOW);
  }
  
  // Pequeno delay para não sobrecarregar o processador
  delay(50);
}

