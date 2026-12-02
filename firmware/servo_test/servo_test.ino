// BallGrip - Servo-Test fuer Seeed XIAO ESP32-C5
// Faehrt den Servo ununterbrochen zwischen 30 und 150 Grad hin und her.
// Das Signal kommt gleichzeitig an D0 UND an D5 heraus:
// Bewegt sich nichts an D0, das orange Kabel an D5 stecken.
//
// XIAO-Beschriftung: D0 = GPIO1, D5 = GPIO24, LED = GPIO27

const int PIN_A   = 1;    // Loetpunkt D0
const int PIN_B   = 24;   // Loetpunkt D5
const int LED_PIN = 27;

void setzeWinkel(int pin, int grad) {
  uint32_t puls_us = 500 + (uint32_t)grad * 2000 / 180;
  ledcWrite(pin, puls_us * ((1UL << 14) - 1) / 20000);
}

void setup() {
  Serial.begin(115200);
  delay(1500);
  pinMode(LED_PIN, OUTPUT);
  bool okA = ledcAttach(PIN_A, 50, 14);
  bool okB = ledcAttach(PIN_B, 50, 14);
  Serial.println("Servo-Test");
  Serial.println(okA ? "Signal an D0: OK" : "Signal an D0: FEHLER");
  Serial.println(okB ? "Signal an D5: OK" : "Signal an D5: FEHLER");
}

void loop() {
  for (int g = 30; g <= 150; g++) { setzeWinkel(PIN_A, g); setzeWinkel(PIN_B, g); delay(10); }
  digitalWrite(LED_PIN, HIGH);
  Serial.println("Servo bei 150 Grad");
  delay(500);
  for (int g = 150; g >= 30; g--) { setzeWinkel(PIN_A, g); setzeWinkel(PIN_B, g); delay(10); }
  digitalWrite(LED_PIN, LOW);
  Serial.println("Servo bei 30 Grad");
  delay(500);
}
