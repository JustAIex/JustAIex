// BallGrip mit Automatik - Seeed XIAO ESP32-C5 (Arduino)
//
// 1x druecken  : Greifer zu / auf (wie bisher)
// 3x schnell   : Automatik an / aus  (Krallen wackeln: 2x = an, 1x = aus)
//
// Automatik: 1x druecken -> Greifer schliesst um den Ball
//            -> 2 s Zeit, den Schlaeger zu dir zu holen -> Greifer oeffnet
//            -> Ball nehmen -> nach 1,5 s schliesst der Greifer wieder
// Ein Druck waehrend des Ablaufs bricht ihn ab und schaltet sofort um.
//
// Gelbe LED auf dem XIAO:
//   normal, offen ............ aus
//   normal, zu ............... dauerhaft an
//   Automatik, offen ......... kurzer Blitz jede Sekunde
//   Automatik, zu ............ an, jede Sekunde kurz aus
//   2 s bis zum Oeffnen ...... schnelles Blinken
//   1,5 s bis zum Schliessen . Doppelblitz ("Ball nehmen")
//
// Anschluesse: Servo-Signal an D0 (GPIO1), Taster zwischen D1 (GPIO0) und GND, LED an GPIO27.

const int SERVO_PIN  = 1;   // D0
const int TASTER_PIN = 0;   // D1
const int LED_PIN    = 27;  // gelbe LED auf dem XIAO

// --- Hier einstellen -------------------------------------------------
const int WINKEL_AUF = 70;    // Servowinkel "offen"  (Mechanik: nicht unter 60)
const int WINKEL_ZU  = 110;   // Servowinkel "zu"     (Mechanik: nicht ueber 121)
const int SCHRITT_MS = 15;    // Pause pro Grad: groesser = langsamer

const unsigned long ZEIT_BIS_OEFFNEN = 2000;  // ms nach dem Greifen, bis die Kralle oeffnet
const unsigned long ZEIT_BIS_ZU      = 1500;  // ms nach dem Oeffnen, bis sie wieder schliesst
const unsigned long KLICK_FENSTER    = 400;   // ms: so lange wird auf den naechsten Klick gewartet
const unsigned long ENTPRELLEN       = 30;    // ms
const int LED_AN = HIGH;                       // falls die LED genau falsch herum leuchtet: LOW eintragen
// ---------------------------------------------------------------------

const int PWM_FREQ = 50;
const int PWM_BITS = 14;

int  winkel      = WINKEL_AUF;
bool geschlossen = false;
bool automatik   = false;

enum Ablauf { RUHE, WARTE_OEFFNEN, WARTE_SCHLIESSEN };
Ablauf ablauf = RUHE;
unsigned long ablaufStart = 0;

// Taster (entprellt, zaehlt Klicks)
bool tasterRoh = HIGH, tasterStabil = HIGH;
unsigned long rohZeit = 0, letzterKlick = 0;
int klicks = 0;

void setzeWinkel(int grad) {
  uint32_t puls_us = 500 + (uint32_t)grad * 2000 / 180;          // 0,5 ms .. 2,5 ms
  uint32_t duty    = puls_us * ((1UL << PWM_BITS) - 1) / 20000;
  ledcWrite(SERVO_PIN, duty);
}

// LED-Muster je nach Zustand (wird staendig aufgerufen, auch waehrend der Servo faehrt)
void ledAktualisieren() {
  unsigned long t = millis();
  bool an;
  if (ablauf == WARTE_OEFFNEN)         an = (t / 100) % 2;                              // schnelles Blinken
  else if (ablauf == WARTE_SCHLIESSEN) { unsigned long p = t % 600; an = p < 100 || (p >= 200 && p < 300); }  // Doppelblitz
  else if (automatik)                  an = geschlossen ? (t % 1000) < 850 : (t % 1000) < 120;
  else                                 an = geschlossen;
  digitalWrite(LED_PIN, an ? LED_AN : !LED_AN);
}

void fahre(int ziel) {
  int richtung = (ziel > winkel) ? 1 : -1;
  while (winkel != ziel) { winkel += richtung; setzeWinkel(winkel); ledAktualisieren(); delay(SCHRITT_MS); }
}

void schliessen() {
  fahre(WINKEL_ZU);
  geschlossen = true;
  Serial.println("zu");
}

void oeffnen() {
  fahre(WINKEL_AUF);
  geschlossen = false;
  Serial.println("auf");
}

// kurzes Wackeln der Krallen als Rueckmeldung (bleibt im erlaubten Bereich)
void wackeln(int anzahl) {
  int start = winkel;
  int ziel  = geschlossen ? WINKEL_ZU - 6 : WINKEL_AUF + 6;
  for (int i = 0; i < anzahl; i++) {
    fahre(ziel);  delay(60);
    fahre(start); delay(150);
  }
}

void einzelKlick() {
  if (ablauf != RUHE) {                       // laufenden Automatik-Ablauf abbrechen
    ablauf = RUHE;
    Serial.println("Ablauf abgebrochen");
    if (geschlossen) oeffnen(); else schliessen();
    return;
  }
  if (geschlossen) {
    oeffnen();
  } else {
    schliessen();
    if (automatik) {
      ablauf = WARTE_OEFFNEN;
      ablaufStart = millis();
      Serial.println("Automatik: oeffnet in 2 s");
    }
  }
}

void automatikUmschalten() {
  automatik = !automatik;
  ablauf = RUHE;
  Serial.println(automatik ? "Automatik AN" : "Automatik AUS");
  wackeln(automatik ? 2 : 1);
}

void setup() {
  pinMode(TASTER_PIN, INPUT_PULLUP);
  pinMode(LED_PIN, OUTPUT);
  ledcAttach(SERVO_PIN, PWM_FREQ, PWM_BITS);
  setzeWinkel(winkel);                         // beim Einschalten: offen, Automatik aus
  Serial.begin(115200);
  Serial.println("BallGrip bereit (3x druecken = Automatik)");
}

void loop() {
  unsigned long jetzt = millis();

  // Taster entprellen und Klicks zaehlen
  bool roh = digitalRead(TASTER_PIN);
  if (roh != tasterRoh) { tasterRoh = roh; rohZeit = jetzt; }
  if (jetzt - rohZeit > ENTPRELLEN && roh != tasterStabil) {
    tasterStabil = roh;
    if (tasterStabil == LOW) { klicks++; letzterKlick = jetzt; }
  }

  // Klickfolge auswerten, wenn losgelassen und kein weiterer Klick mehr kommt
  if (klicks > 0 && tasterStabil == HIGH && jetzt - letzterKlick > KLICK_FENSTER) {
    if (klicks >= 3)       automatikUmschalten();
    else if (klicks == 1)  einzelKlick();
    // 2 Klicks: nichts tun
    klicks = 0;
  }

  // Automatik-Ablauf
  if (ablauf == WARTE_OEFFNEN && millis() - ablaufStart >= ZEIT_BIS_OEFFNEN) {
    oeffnen();
    ablauf = WARTE_SCHLIESSEN;
    ablaufStart = millis();
    Serial.println("Automatik: Ball nehmen, schliesst in 1,5 s");
  } else if (ablauf == WARTE_SCHLIESSEN && millis() - ablaufStart >= ZEIT_BIS_ZU) {
    schliessen();
    ablauf = RUHE;
  }

  ledAktualisieren();
  delay(2);
}
