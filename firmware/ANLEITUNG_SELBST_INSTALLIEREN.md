# BallGrip: Chip selbst einrichten (Windows, Arduino IDE)

Du brauchst: PC mit Windows, den XIAO ESP32-C5, ein USB-C-**Datenkabel** und die beiden Programmdateien `ballgrip_xiao_c5.ino` und `servo_einstellen.ino`.
Die Arduino IDE ist auf Englisch, deshalb stehen die Menünamen hier auf Englisch.

## Teil A: Einmal vorbereiten (ca. 15 Minuten)

**Schritt 1: Arduino IDE installieren**
- Auf **arduino.cc/en/software** gehen, **Arduino IDE 2** für Windows herunterladen und installieren.
- *Warum?* Mit diesem Programm schreibst du Code und lädst ihn auf den Chip.

**Schritt 2: ESP32-Boards bekannt machen**
- Arduino IDE öffnen, oben **File → Preferences…** (oder **Strg + Komma**).
- Unten ins Feld **Additional boards manager URLs** diesen Link einfügen:
  `https://espressif.github.io/arduino-esp32/package_esp32_index.json`
- **OK** klicken.
- *Warum?* Arduino kennt von Haus aus nur eigene Boards. Über diesen Link findet es die ESP32-Chips.
- *Tipp:* Im selben Fenster kannst du bei **Language** auf **Deutsch** stellen.

**Schritt 3: ESP32-Paket installieren**
- Links das **zweite Symbol** anklicken (kleine Platine, **Boards Manager**).
- Ins Suchfeld **esp32** tippen.
- Bei **esp32 by Espressif Systems** (nicht „Arduino ESP32 Boards“) die **höchste Version** auswählen, mindestens **3.3.1**, und **INSTALL** klicken.
- Warten, bis **INSTALLED** dasteht (ein paar Minuten). Danach die Arduino IDE **schließen und neu öffnen**.
- *Warum?* Das Paket übersetzt dein Programm für den Chip. Erst ab 3.3.1 ist der XIAO ESP32-C5 dabei.

## Teil B: Programm auf den Chip laden

**Schritt 4: Programmdatei richtig ablegen**
- Auf dem Desktop einen Ordner **`ballgrip_xiao_c5`** anlegen (Rechtsklick → Neu → Ordner).
- Die Datei **`ballgrip_xiao_c5.ino`** hineinlegen und doppelklicken. Sie öffnet sich in der Arduino IDE.
- *Warum?* Arduino verlangt, dass Ordner und Datei gleich heißen.

**Schritt 5: XIAO anschließen**
- XIAO mit dem USB-C-Kabel direkt an den PC stecken (nicht über einen Hub).
- Ist der Greifer schon verdrahtet: einfach einstecken, das ist sicher. Der Schiebeschalter darf an oder aus sein.
- *Achtung:* Viele Kabel können nur laden. Wird der Chip nicht erkannt, anderes Kabel nehmen (z. B. vom Handy).

**Schritt 6: Board auswählen**
- Oben **Tools → Board → esp32** und in der langen Liste **XIAO_ESP32C5** anklicken.
- *Warum?* Die IDE muss wissen, für welchen Chip sie übersetzt.

**Schritt 7: Anschluss (Port) auswählen**
- **Tools → Port** und den **COM-Port** wählen, der erscheint (z. B. COM3, COM5).
- Unsicher, welcher? XIAO kurz abziehen und wieder einstecken: der Port, der verschwindet und wiederkommt, ist er.
- *Warum?* Darüber schickt der PC das Programm zum Chip.

**Schritt 8: Textausgabe einschalten**
- **Tools → USB CDC On Boot → Enabled**.
- *Warum?* Dann kann der Chip Meldungen wie „BallGrip bereit“ auf den Bildschirm schicken.

**Schritt 9: Hochladen**
- Oben links auf den **Pfeil nach rechts (→, Upload)** klicken.
- Unten läuft Text durch, am Ende steht **„Hard resetting…“**. Dann ist das Programm drauf.
- *Warum?* Das nennt man **flashen**: Das Programm wird übersetzt und auf den Chip geschrieben.

## Teil C: Testen

**Schritt 10: Funktioniert der Chip?**
- Oben rechts auf die **Lupe** klicken (**Serial Monitor**), unten rechts **115200 baud** einstellen.
- Einmal die kleine Taste **R** auf dem XIAO drücken. Es erscheint **„BallGrip bereit“**.
- Den Knopf am Schläger drücken (oder D1 kurz mit GND verbinden): abwechselnd **„zu“** und **„auf“**, die gelbe LED wechselt, der Servo fährt.
- Mit den sicheren Startwerten (70° offen, 110° zu) schließt der Greifer erst teilweise. Das ist Absicht.

## Teil D: Winkel genau einstellen

**Schritt 11: Einstellprogramm laden**
- Ordner **`servo_einstellen`** auf dem Desktop anlegen, **`servo_einstellen.ino`** hineinlegen, doppelklicken.
- Board und Port bleiben gleich. Auf den **Pfeil (Upload)** klicken.
- **Serial Monitor** öffnen (115200). Es erscheint „Winkel 60..121 eingeben“.

**Schritt 12: Werte suchen**
- Oben im Eingabefeld des Monitors eine Zahl eintippen und **Enter**. Der Servo fährt langsam dorthin. Erlaubt sind nur 60 bis 121, damit nichts anstößt.
- **OFFEN:** Zahlen wie 70, 65, 60 probieren, bis die Krallen ganz offen sind, ohne anzustoßen. Zahl merken.
- **ZU:** Ball unter den Greifer legen, Zahlen wie 100, 110, 115 probieren, bis der Ball **fest** gehalten wird. Nicht weiter: sonst drückt der Servo dauernd und brummt.
- In **5er-Schritten** gehen. Brummt der Servo oder bleibt stehen: sofort eine Zahl zurück.

**Schritt 13: Werte eintragen**
- `ballgrip_xiao_c5.ino` wieder öffnen und oben die Zahlen ersetzen:
  `const int WINKEL_AUF = 70;` → deine OFFEN-Zahl
  `const int WINKEL_ZU  = 110;` → deine ZU-Zahl
- Speichern (**Strg + S**) und wieder hochladen (**Pfeil**). Fertig.
- Dreht der Servo falsch herum (schließt statt öffnet): die beiden Zahlen tauschen.

## Wenn etwas nicht klappt

| Problem | Lösung |
|---|---|
| Unter **Tools → Port** steht nichts | Anderes USB-C-Kabel, direkt am PC einstecken. Dann Boot-Modus: Taste **B** gedrückt halten, kurz **R** drücken, **B** loslassen. |
| „Failed to connect“ beim Hochladen | Boot-Modus wie oben, dann nochmal hochladen und danach einmal **R** drücken. |
| **XIAO_ESP32C5** nicht in der Liste | Im Boards Manager das esp32-Paket auf die neueste Version bringen, IDE neu starten. Notlösung: **ESP32C5 Dev Module** wählen, das Programm läuft damit auch. |
| Im Monitor erscheint nichts | Schritt 8 prüfen, 115200 baud einstellen, nochmal hochladen, **R** drücken. |
| XIAO startet neu, wenn der Servo fährt | Akku fast leer, oder der Elko fehlt bzw. ist falsch herum (Streifen = Minus). |
| Servo zuckt oder macht nichts | Orange an D0, Rot an Akku + (hinter dem Schalter), Braun an Akku −, Schalter auf **Ein**. |

**Wichtig:** Am **5V-Pin** des XIAO bleibt nichts angeschlossen. Der Akku hängt an den **BAT-Pads** auf der Rückseite.
