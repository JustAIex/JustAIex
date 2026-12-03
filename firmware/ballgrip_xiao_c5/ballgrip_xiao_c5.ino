// BallGrip - Steuerung fuer Seeed XIAO ESP32-C5 (Arduino IDE)
// Taster druecken -> Greifer schliesst, nochmal druecken -> Greifer oeffnet.
//
// Board in der Arduino IDE: "XIAO_ESP32C5" (Paket "esp32" von Espressif ab 3.3.1)
//                       oder "ESP32C5 Dev Module" (ab 3.3.0) - das Programm laeuft mit beiden.
//
// Anschluesse:  Servo-Signal (orange) -> D0
//               Taster zwischen D1 und GND
//               Servo rot -> Akku + (hinter dem Schalter), Servo braun -> Akku -
//               Akku an BAT+/BAT- (Rueckseite), Elko 470 uF parallel zum Servo, 5V-Pin frei lassen

// GPIO-Nummern direkt, damit es mit beiden Board-Eintraegen geht:
// XIAO-Beschriftung D0 = GPIO1, D1 = GPIO0, gelbe LED = GPIO27
const int SERVO_PIN  = 1;   // Loetpunkt D0
const int TASTER_PIN = 0;   // Loetpunkt D1
const int LED_PIN    = 27;  // LED auf dem XIAO

// --- Hier einstellen -------------------------------------------------
// SICHERE STARTWERTE fuer den ersten Test: 10 Grad Abstand zu beiden Enden
// des Greifers (laut Modell ganz offen ca. 60, ganz zu ca. 121).
// Wenn alles passt, mit servo_einstellen.ino die echten Werte suchen.
const int WINKEL_AUF = 70;   // Servowinkel fuer "offen"       (0..180)
const int WINKEL_ZU  = 110;  // Servowinkel fuer "geschlossen" (0..180)
const int SCHRITT_MS = 15;   // Pause pro Grad: groesser = langsamer
// ---------------------------------------------------------------------

const int PWM_FREQ = 50;     // Servos erwarten 50 Hz
const int PWM_BITS = 14;     // Aufloesung des PWM-Signals

int  winkel      = WINKEL_AUF;
bool geschlossen = false;

void setzeWinkel(int grad) {
  uint32_t puls_us = 500 + (uint32_t)grad * 2000 / 180;          // 0,5 ms .. 2,5 ms
  uint32_t duty    = puls_us * ((1UL << PWM_BITS) - 1) / 20000;  // Anteil an 20 ms
  ledcWrite(SERVO_PIN, duty);
}

void fahre(int ziel) {
  int richtung = (ziel > winkel) ? 1 : -1;
  while (winkel != ziel) {
    winkel += richtung;
    setzeWinkel(winkel);
    delay(SCHRITT_MS);
  }
}

void setup() {
  pinMode(TASTER_PIN, INPUT_PULLUP);
  pinMode(LED_PIN, OUTPUT);
  ledcAttach(SERVO_PIN, PWM_FREQ, PWM_BITS);
  setzeWinkel(winkel);                 // beim Einschalten: offen
  Serial.begin(115200);
  Serial.println("BallGrip bereit");
}

void loop() {
  if (digitalRead(TASTER_PIN) == LOW) {          // gedrueckt
    delay(30);                                   // entprellen
    if (digitalRead(TASTER_PIN) == LOW) {
      fahre(geschlossen ? WINKEL_AUF : WINKEL_ZU);
      geschlossen = !geschlossen;
      digitalWrite(LED_PIN, geschlossen ? HIGH : LOW);
      Serial.println(geschlossen ? "zu" : "auf");
      while (digitalRead(TASTER_PIN) == LOW) {   // auf Loslassen warten
        delay(10);
      }
      delay(80);
    }
  }
  delay(10);
}
