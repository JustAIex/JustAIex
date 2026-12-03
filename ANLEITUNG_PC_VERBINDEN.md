# BallGrip am PC programmieren – Anleitung zum Weitergeben an Claude

## Teil 1: Was du selbst tun musst (2 Minuten)

Ein normaler Chat im Browser (claude.ai) kann **nicht** auf deinen PC zugreifen. Dafür brauchst du **Claude Code** in der **Claude Desktop-App**:

1. Claude Desktop-App auf dem PC installieren (claude.ai/download) und anmelden.
2. In der App auf **Code** wechseln und eine neue Sitzung starten. Als Ordner deinen **Desktop** auswählen (oder einen Ordner `BallGrip` darauf).
3. Den XIAO mit einem **USB-C-Datenkabel** an den PC stecken.
4. **Teil 2 komplett kopieren** (alles ab der Linie unten bis zum Ende) und als erste Nachricht einfügen.
5. Claude fragt bei jedem Befehl nach. Lies kurz, was es tun will, und bestätige.

---

## Teil 2: Auftrag für Claude (komplett kopieren)

Du arbeitest auf meinem **Windows-PC**. Hilf mir, mein Projekt **BallGrip** zu programmieren: ein 3D-gedruckter Greifer an einem Tennisschläger, der mit einem Servo einen Tennisball greift. Ich bin Anfänger. Erkläre jeden Schritt kurz und auf Deutsch, frag vor dem Installieren von Software nach, und sag mir genau, wenn ich etwas mit den Händen machen muss (Kabel, Tasten).

### Hardware (fertig gebaut und verlötet)

- **Mikrocontroller:** Seeed Studio **XIAO ESP32-C5** (21 × 17,8 mm, USB-C, eingebauter Akku-Lader).
- **Servo:** MG90S. Signal (orange) an **D0 = GPIO1**. Rot an Akku + (hinter dem Schiebeschalter), braun an Akku −.
- **Taster:** runder Metall-Taster. Seine zwei goldenen Fahnen an **D1 = GPIO0** und **GND**. Im Programm mit internem Pull-up, gedrückt = LOW.
- **LED:** gelbe User-LED auf dem XIAO an **GPIO27**.
- **Akku:** LiPo 3,7 V mit Schutzschaltung an den **BAT+/BAT−-Pads** auf der Rückseite des XIAO, über einen Schiebeschalter. Ein Elko 470 µF liegt parallel zum Servo.
- **Der 5V-Pin des XIAO ist frei** und darf nicht angeschlossen werden.
- USB-C einstecken ist sicher, auch wenn der Akku dran ist. Zum Laden muss der Schiebeschalter auf Ein stehen.

Pinbelegung laut Arduino-ESP32-Paket (`variants/XIAO_ESP32C5/pins_arduino.h`): D0=GPIO1, D1=GPIO0, D2=GPIO25, D3=GPIO7, D4=GPIO23, D5=GPIO24, D6=GPIO11, D7=GPIO12, D8=GPIO8, D9=GPIO9, D10=GPIO10, LED_BUILTIN=GPIO27.

### Mechanik (wichtig für die Servowinkel)

Laut 3D-Modell ist der Greifer bei etwa **60°** ganz offen und bei etwa **121°** ganz zu. Darüber hinaus stößt die Mechanik an und kann brechen. **Gib nie Winkel außerhalb von 60 bis 121 aus, ohne mich vorher zu fragen.** Neue Werte immer in kleinen Schritten (5°) ausprobieren.

### Schritt 1: Werkzeug einrichten

1. Prüfen, ob `arduino-cli` installiert ist (`arduino-cli version`). Wenn nicht, nach Rückfrage installieren, z. B. mit `winget install ArduinoSA.CLI`, danach ein neues Terminal öffnen.
2. Einrichten:
   ```
   arduino-cli config init
   arduino-cli config add board_manager.additional_urls https://espressif.github.io/arduino-esp32/package_esp32_index.json
   arduino-cli core update-index
   arduino-cli core install esp32:esp32
   ```
3. Prüfen: `arduino-cli core list` muss **esp32:esp32 in Version 3.3.1 oder neuer** zeigen. Ältere Versionen kennen den XIAO ESP32-C5 nicht. `arduino-cli board listall XIAO_ESP32C5` muss das Board finden.

### Schritt 2: Programm anlegen

Lege den Ordner `ballgrip_xiao_c5` auf dem Desktop an und darin die Datei `ballgrip_xiao_c5.ino` mit genau diesem Inhalt:

```cpp
// BallGrip - Steuerung fuer Seeed XIAO ESP32-C5 (Arduino)
// Taster druecken -> Greifer schliesst, nochmal druecken -> Greifer oeffnet.
// Servo-Signal an D0 (GPIO1), Taster zwischen D1 (GPIO0) und GND, LED an GPIO27.

const int SERVO_PIN  = 1;   // D0
const int TASTER_PIN = 0;   // D1
const int LED_PIN    = 27;  // gelbe LED

// --- Hier einstellen -------------------------------------------------
// Sichere Startwerte: 10 Grad Abstand zu beiden Enden (Mechanik: offen ca. 60, zu ca. 121)
const int WINKEL_AUF = 70;   // Servowinkel fuer "offen"
const int WINKEL_ZU  = 110;  // Servowinkel fuer "geschlossen"
const int SCHRITT_MS = 15;   // Pause pro Grad: groesser = langsamer
// ---------------------------------------------------------------------

const int PWM_FREQ = 50;     // Servos erwarten 50 Hz
const int PWM_BITS = 14;

int  winkel      = WINKEL_AUF;
bool geschlossen = false;

void setzeWinkel(int grad) {
  uint32_t puls_us = 500 + (uint32_t)grad * 2000 / 180;          // 0,5 ms .. 2,5 ms
  uint32_t duty    = puls_us * ((1UL << PWM_BITS) - 1) / 20000;
  ledcWrite(SERVO_PIN, duty);
}

void fahre(int ziel) {
  int richtung = (ziel > winkel) ? 1 : -1;
  while (winkel != ziel) { winkel += richtung; setzeWinkel(winkel); delay(SCHRITT_MS); }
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
  if (digitalRead(TASTER_PIN) == LOW) {
    delay(30);                                   // entprellen
    if (digitalRead(TASTER_PIN) == LOW) {
      fahre(geschlossen ? WINKEL_AUF : WINKEL_ZU);
      geschlossen = !geschlossen;
      digitalWrite(LED_PIN, geschlossen ? HIGH : LOW);
      Serial.println(geschlossen ? "zu" : "auf");
      while (digitalRead(TASTER_PIN) == LOW) delay(10);
      delay(80);
    }
  }
  delay(10);
}
```

### Schritt 3: Hochladen

1. Port finden: `arduino-cli board list`. Der XIAO erscheint als COM-Port (z. B. „USB Serial Device“ oder „USB JTAG/serial debug unit“).
2. Kompilieren und hochladen (COMx durch den gefundenen Port ersetzen):
   ```
   arduino-cli compile --fqbn esp32:esp32:XIAO_ESP32C5:CDCOnBoot=cdc ballgrip_xiao_c5
   arduino-cli upload -p COMx --fqbn esp32:esp32:XIAO_ESP32C5:CDCOnBoot=cdc ballgrip_xiao_c5
   ```
3. Testen: `arduino-cli monitor -p COMx -c baudrate=115200` läuft, bis man es beendet. Starte es so, dass es dich nicht blockiert (z. B. mit Zeitlimit), und bitte mich, die Taste **R** auf dem XIAO zu drücken. Erwartet: „BallGrip bereit“, bei jedem Tastendruck abwechselnd „zu“ und „auf“.

### Wenn etwas nicht klappt

- **Kein COM-Port:** Mich bitten, ein anderes USB-C-Kabel zu nehmen (viele können nur laden) und direkt am PC einzustecken. Im Geräte-Manager unter „Anschlüsse (COM & LPT)“ nachsehen.
- **„Failed to connect“ beim Hochladen:** Mich bitten, den Boot-Modus zu starten: Taste **B** gedrückt halten, kurz **R** drücken, **B** loslassen. Dann erneut hochladen und danach einmal **R** drücken.
- **Board „XIAO_ESP32C5“ unbekannt:** esp32-Paket aktualisieren. Notlösung: FQBN `esp32:esp32:esp32c5` („ESP32C5 Dev Module“). Das Programm nutzt GPIO-Nummern direkt und läuft auch so.
- **XIAO startet neu, wenn der Servo fährt** (im Monitor erscheint wieder „BallGrip bereit“): Akku fast leer oder Elko fehlt bzw. ist verpolt. Mich das prüfen lassen.

### Danach: Winkel genau einstellen

Hilf mir, die echten Werte für `WINKEL_AUF` und `WINKEL_ZU` zu finden. Lade dafür dieses Einstellprogramm (Ordner `servo_einstellen`), das einen Winkel aus dem seriellen Monitor annimmt. Ich schaue auf den Greifer und sage dir, wann er ganz offen ist und wann er den Ball fest hält. Bleib zwischen 60 und 121 Grad.

```cpp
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
```

Zum Senden eines Winkels: `arduino-cli monitor -p COMx -c baudrate=115200` öffnen und die Zahl eintippen, oder mich die Zahl eintippen lassen.

Wenn wir die Werte haben, trage sie im BallGrip-Programm ein und lade es wieder hoch. Falls der Servo falsch herum dreht (schließt statt öffnet), die beiden Werte tauschen.

### Weitere Infos

Bauplan, 3D-Modell und alle Programme liegen auf GitHub: https://github.com/JustAIex/JustAIex/tree/claude/tennis-racket-gripper-arm-0uffd9 (Ordner `firmware/`, Bauplan `BAUPLAN.md`).
