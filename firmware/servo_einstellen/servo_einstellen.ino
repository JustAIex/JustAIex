// BallGrip - Servo einstellen (Seeed XIAO ESP32-C5)
// Im Serial Monitor (115200 Baud) eine Zahl von 0 bis 180 eintippen und Enter druecken.
// Der Servo faehrt langsam auf diesen Winkel. So findest du die Werte fuer
// WINKEL_AUF und WINKEL_ZU im BallGrip-Programm.
//
// Das Signal kommt an D0 und D5 heraus (D0 = GPIO1, D5 = GPIO24).

const int PIN_A = 1;    // Loetpunkt D0
const int PIN_B = 24;   // Loetpunkt D5

int winkel = 90;

void setzeWinkel(int grad) {
  uint32_t duty = (500 + (uint32_t)grad * 2000 / 180) * ((1UL << 14) - 1) / 20000;
  ledcWrite(PIN_A, duty);
  ledcWrite(PIN_B, duty);
}

void setup() {
  Serial.begin(115200);
  delay(1500);
  ledcAttach(PIN_A, 50, 14);
  ledcAttach(PIN_B, 50, 14);
  setzeWinkel(winkel);
  Serial.println("Servo einstellen: Zahl von 0 bis 180 eintippen und Enter druecken.");
  Serial.println("Start bei 90 Grad.");
}

void loop() {
  if (Serial.available()) {
    int ziel = Serial.parseInt();
    while (Serial.available()) Serial.read();          // Rest der Zeile verwerfen
    ziel = constrain(ziel, 0, 180);
    int richtung = (ziel > winkel) ? 1 : -1;
    while (winkel != ziel) { winkel += richtung; setzeWinkel(winkel); delay(15); }
    Serial.print("Servo steht jetzt bei ");
    Serial.print(winkel);
    Serial.println(" Grad");
  }
}
