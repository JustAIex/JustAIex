// BallGrip - Servo einstellen (Seeed XIAO ESP32-C5)
// Servo einstellen: Zahl (Grad) im seriellen Monitor senden, Servo faehrt langsam dorthin.
const int PIN = 1;   // D0
int winkel = 90;
void setzeWinkel(int g) { ledcWrite(PIN, (500 + (uint32_t)g * 2000 / 180) * ((1UL << 14) - 1) / 20000); }
void setup() {
  Serial.begin(115200); delay(1500);
  ledcAttach(PIN, 50, 14); setzeWinkel(winkel);
  Serial.println("Winkel 60..121 eingeben");
}
void loop() {
  if (Serial.available()) {
    int ziel = constrain(Serial.parseInt(), 60, 121);
    while (Serial.available()) Serial.read();
    int r = (ziel > winkel) ? 1 : -1;
    while (winkel != ziel) { winkel += r; setzeWinkel(winkel); delay(15); }
    Serial.print("Servo bei "); Serial.println(winkel);
  }
}
