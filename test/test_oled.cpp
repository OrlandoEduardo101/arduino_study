/*
 * Teste Simples do Display OLED 96x16
 * 
 * Este código testa apenas o display OLED, sem o mouse jiggler.
 * Use este código para verificar se o display está funcionando
 * antes de integrá-lo ao projeto principal.
 * 
 * Hardware necessário:
 * - Arduino Nano (ou Pro Micro/Leonardo/Micro)
 * - Display OLED 96x16 SSD1306
 * - Pull-up resistors 4.7kΩ (SDA-VCC e SCL-VCC) - RECOMENDADO
 * 
 * Conexões:
 * - VCC -> 5V (ou 3.3V se display for 3.3V)
 * - GND -> GND
 * 
 * PINOS I2C (dependem da placa):
 * - Arduino Nano: SDA -> A4, SCL -> A5
 * - Pro Micro/Leonardo: SDA -> Pino 2, SCL -> Pino 3
 */

#include <Arduino.h>
#include <U8g2lib.h>

#ifdef U8X8_HAVE_HW_I2C
#include <Wire.h>
#endif

// Display OLED 96x16 (0.69" EastRising)
U8G2_SSD1306_96X16_ER_F_HW_I2C u8g2(U8G2_R0, /* reset=*/ U8X8_PIN_NONE);

// LED para feedback visual
const int LED_PIN = LED_BUILTIN;

// Contador para animação
int counter = 0;
unsigned long lastUpdate = 0;

void setup() {
  // Configura LED
  pinMode(LED_PIN, OUTPUT);
  digitalWrite(LED_PIN, LOW);
  
  // Pisca LED 3 vezes para indicar início
  for (int i = 0; i < 3; i++) {
    digitalWrite(LED_PIN, HIGH);
    delay(200);
    digitalWrite(LED_PIN, LOW);
    delay(200);
  }
  
  // Inicializa Serial para debug
  Serial.begin(9600);
  delay(100);
  
  Serial.println("\n=== Teste Display OLED 96x16 ===");
  Serial.println("Inicializando...");
  
  // ETAPA 1: Reset dos pinos I2C
  Serial.println("ETAPA 1: Resetando pinos I2C...");
  // Arduino Nano: A4=SDA, A5=SCL
  // Pro Micro: 2=SDA, 3=SCL
  #if defined(__AVR_ATmega328P__) || defined(__AVR_ATmega328__)
    // Arduino Nano/UNO
    pinMode(A4, INPUT); // SDA
    pinMode(A5, INPUT); // SCL
    Serial.println("  OK - Pinos resetados (SDA=A4, SCL=A5) - Arduino Nano");
  #else
    // Pro Micro/Leonardo
    pinMode(2, INPUT); // SDA
    pinMode(3, INPUT); // SCL
    Serial.println("  OK - Pinos resetados (SDA=2, SCL=3) - Pro Micro/Leonardo");
  #endif
  delay(10);
  
  // ETAPA 2: Inicializa I2C
  Serial.println("ETAPA 2: Inicializando I2C...");
  Wire.begin();
  delay(10);
  Serial.println("  OK - I2C inicializado");
  
  // ETAPA 3: Verifica se display responde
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
    while(1) {
      // Pisca LED rapidamente para indicar erro
      digitalWrite(LED_PIN, HIGH);
      delay(100);
      digitalWrite(LED_PIN, LOW);
      delay(100);
    }
  } else if (error == 0) {
    Serial.print("OK! (");
    Serial.print(scanTime);
    Serial.println("ms)");
    Serial.println("  Display encontrado no endereco 0x3C");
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
    while(1) {
      // Pisca LED rapidamente para indicar erro
      digitalWrite(LED_PIN, HIGH);
      delay(100);
      digitalWrite(LED_PIN, LOW);
      delay(100);
    }
  }
  
  // ETAPA 4: Inicializa biblioteca U8g2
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
  
  // ETAPA 5: Teste de escrita
  Serial.println("ETAPA 5: Testando escrita no display...");
  u8g2.clearBuffer();
  u8g2.setFont(u8g2_font_6x10_tr);
  u8g2.drawStr(0, 10, "Teste OLED");
  u8g2.drawStr(0, 16, "96x16 OK!");
  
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
  Serial.println("O display deve mostrar 'Teste OLED' e '96x16 OK!'");
  Serial.println("Agora vai mostrar uma animacao de contador...");
  Serial.println("");
  
  // LED indica sucesso
  digitalWrite(LED_PIN, HIGH);
  
  lastUpdate = millis();
}

void loop() {
  // Atualiza display a cada 500ms
  if (millis() - lastUpdate >= 500) {
    // Limpa buffer
    u8g2.clearBuffer();
    u8g2.setFont(u8g2_font_6x10_tr);
    
    // Linha 1: Título
    u8g2.drawStr(0, 10, "Teste OLED");
    
    // Linha 2: Contador animado
    char counterStr[20];
    snprintf(counterStr, sizeof(counterStr), "Cont: %d", counter);
    u8g2.drawStr(0, 16, counterStr);
    
    // Envia para display
    u8g2.sendBuffer();
    
    // Incrementa contador
    counter++;
    if (counter > 9999) counter = 0;
    
    // Debug no Serial (a cada 2 segundos)
    if (counter % 4 == 0) {
      Serial.print("Contador: ");
      Serial.println(counter);
    }
    
    lastUpdate = millis();
  }
  
  // Pequeno delay
  delay(10);
}

