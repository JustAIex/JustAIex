# Bauplan: Ballgreifer für die Tennisschläger-Spitze (Entwurf v0.2)

Ein 4‑Finger‑Greifer („Kralle“), der mit Kabelbindern an der Schlägerspitze sitzt.
Schläger auf den Ball drücken, Taster drücken: Greifer schließt. Nochmal drücken: Greifer öffnet.

> **Stand:** Entwurf v0.2, alle Teile in **PLA**. Der Sattel passt ohne Messen auf übliche Schläger und wird mit Kabelbindern befestigt.
> Das Modell ist am Rechner auf Kollisionen geprüft und probeweise gesliced, aber noch nicht gebaut und getestet.

| Geschlossen | Offen | Schnitt |
|---|---|---|
| ![geschlossen](bilder/01_geschlossen.png) | ![offen](bilder/02_offen.png) | ![Schnitt](bilder/03_schnitt_zu.png) |

## 1. So funktioniert es

```
   Rahmen (Schlägerspitze)
  ══════════════════════════
  │  Sattel  │  ← mit 3 Kabelbindern am Rahmen
  ├──────────┤
  │ Elektronik│  ← Pico, Lademodul, Step-Up, darunter der Akku
  │  Servo ◯─┐│  ← Servohorn
  │          ││  ← Koppelstange
  ├───┬────┬─┘┤
  │ ●─┤Schie├─● │ ← Schieber fährt 5,6 mm hoch/runter, ● = Fingergelenk
  └─┼─┤ ber ├─┼─┘
    │ └─────┘ │
    │ Anschlag│   ← Ball stößt hier an (Kraft geht in den Rahmen, nicht in den Servo)
    (  Ball   )
     `─┘   └─´    ← Fingerspitzen greifen 30° unter die Ballmitte
```

- **Antrieb:** Der Servo zieht über eine Koppelstange einen Schieber nach oben. Jeder der vier Finger hat innen einen kurzen Hebel mit einer runden Nase, die in einem Schlitz des Schiebers sitzt. Schieber hoch = alle vier Finger schließen gleichzeitig.
- **Halten durch Form:** Geschlossen liegen die Fingerspitzen auf einem Kreis von 58 mm Durchmesser unterhalb der Ballmitte. Der Ball (67 mm) kann nicht herausfallen, auch wenn der Servo kaum Kraft aufbringt.
- **Offen:** ca. 100 mm lichte Weite, man muss den Ball also nicht genau treffen.
- **Kraft (rechnerisch, bei 5 V):** ca. 2 N pro Fingerspitze. Der Ball wiegt 0,57 N.

### Eckdaten

| | |
|---|---|
| Gehäuse | 72 × 46 mm (unten 64 mm breit), 81 mm hoch |
| Überstand über die Schlägerspitze | ca. 130 mm bis zu den Fingerspitzen |
| Fingerschwenk | 20°, Servoweg dafür ca. 60° |
| Zusatzgewicht an der Spitze | ca. 210 g (Schätzung: 160 g Druckteile, 50 g Elektronik und Schrauben) |

## 2. Befestigung am Schläger

Der **Sattel** sitzt außen auf der Rahmenspitze, über dem Kopfschutzband. Drei **Kabelbinder** ziehen ihn auf den Rahmen. Die Saiten bleiben, wie sie sind, du musst nichts neu bespannen und nichts messen.

![Sattel mit Kabelbindern](bilder/08_sattel_kabelbinder.png)

- **Enger Kanal:** Der Kanal ist **23 mm** breit (21‑mm‑Rahmen des Percept 97 plus Kopfschutzband), mit geraden Wänden. Der Rahmen sitzt ohne Spiel. Die **Seitenwände reichen nur 6 mm** am Rahmen herunter (der Rahmen ist ca. 12 mm tief), damit die Kabelbinder darunter um den Rahmen greifen und den Sattel festziehen.
- **Passprobe:** `druck/passprobe_rahmenbreite.3mf` hat vier kurze Kanalstücke mit 22,5 / 23 / 23,5 / 24 mm (1 bis 4 Punkte auf der Unterseite). Auf den Rahmen stecken: Die Breite, die stramm, aber ohne Gewalt passt, als `ch_w` in `cad/greifer.scad` eintragen. Die Krümmung des Kanals (Radius 170 mm) ist auf die flache, isometrische Spitze des Yonex Percept 97 abgestimmt: etwas stärker gekrümmt als die Spitze, dadurch liegt der Sattel an beiden Enden auf und wackelt nicht.
- **Kabelbinder:** 200 × 3,6 mm. Jeder läuft oben quer über den Sattel, an beiden Seiten in einer Nut hinunter und unter dem Rahmen zwischen zwei Längssaiten hindurch. Fest anziehen und den Verschluss unten an den Rahmen drehen. In den Seitennuten darf er nicht sitzen, dort schiebt sich später das Gehäuse drüber.
- Einen Streifen **Moosgummi** (2 mm) in den Kanal kleben. Er gleicht Formabweichungen aus und verhindert Kratzer am Rahmen.
- Das Gehäuse wird danach über den Sattel geschoben und mit 4 Schrauben M3×8 seitlich verschraubt. Sie drehen sich direkt ins PLA, Muttern brauchst du nicht. So lässt sich der Greifer abnehmen, ohne die Kabelbinder zu lösen.

![Sattel](bilder/06_sattel.png)

## 3. Druckteile

### Druckdatei

**`druck/ballgreifer_druckplatte.3mf`** enthält alle 13 Teile: Gehäuse, Sattel, 4 Krallen, Schieber, Koppelstange, Anschlagring, Elektronikträger, Knopfschelle (2 Teile) und Servo-Halteplatte.

Die Datei einfach im Slicer öffnen (Bambu Studio, PrusaSlicer, OrcaSlicer oder Cura). Die Teile liegen schon richtig gedreht auf der Platte, jedes ist ein eigenes Objekt mit Namen.

![Druckplatte](bilder/07_druckplatte.png)

- **Platzbedarf:** 192 × 183 mm, das höchste Teil (Gehäuse) ist 81 mm hoch. Passt auf Druckbetten ab etwa 20 × 20 cm. Bei einem kleineren Bett (z. B. Bambu A1 mini, 18 × 18 cm) im Slicer „Anordnen“ drücken und die übrigen Teile auf eine zweite Platte schieben.
- **Stützen:** keine. Die größten Brücken sind knapp 9 mm breit.
- **Probe-Slice** (PrusaSlicer, Einstellungen wie unten, langsame Standard-Geschwindigkeiten): 165 g PLA, etwa 15 h. Auf schnellen Druckern geht es deutlich schneller.
- PrusaSlicer warnt beim **Schieber** vor „Floating bridge anchors“. Gemeint sind die Dächer über den vier Schlitzen, 8,7 mm breite Brücken, die an beiden Seiten aufliegen. Das druckt PLA sauber. Falls ein Dach doch etwas durchhängt und eine Krallennase klemmt: den Schlitz mit einer Nadelfeile nacharbeiten.

### Logo auf dem Gehäuse

Auf der großen Seite des Gehäuses ist das **BallGrip‑Logo** (Entwurf „Kralle“, mit geöffneten Krallen) 1,0 mm tief eingraviert, 53 × 44 mm groß. Die Wand bleibt dort 1,4 mm dick. Es steht aufrecht, wenn man den Schläger mit der Spitze nach unten hält. Zwischen Krallen und Ball bleiben schmale Stege stehen, damit das Logo auch in einer Farbe lesbar ist. Es wird einfach mitgedruckt, ohne Stützen.

![Logo auf dem Gehäuse](bilder/09_gehaeuse_logo.png)

Ein- und ausschalten lässt es sich in `cad/greifer.scad` mit `logo_on`, die Tiefe mit `logo_tiefe`.

### Einstellungen

Das PLA‑Standardprofil deines Slicers, dazu:

| Einstellung | Wert |
|---|---|
| Material | PLA |
| Düse / Schichthöhe | 0,4 mm / 0,2 mm |
| Wände (Perimeter) | 4 |
| Boden‑ und Deckschichten | je 5 |
| Füllung | 40 %, Gyroid |
| Stützen | aus |

PLA ist steif und druckt sehr maßhaltig. Zwei Dinge musst du beachten:
- **Wärme:** PLA wird ab etwa 55 °C weich. Den Schläger also nicht im heißen Auto oder in der prallen Sonne liegen lassen.
- **Schrauben:** Die Löcher für M3 sind 2,8 mm groß, die Schrauben schneiden sich ihr Gewinde selbst. Langsam eindrehen und nicht überdrehen, sonst reißt das PLA aus.

Wenn du TPU hast, kannst du den Anschlagring daraus drucken, dann rutscht der Ball weniger.

### Einzelteile

| Teil | Datei | Stück |
|---|---|---|
| Sattel | `stl/sattel.stl` | 1 |
| Gehäuse mit Greiferbasis | `stl/gehaeuse.stl` | 1 |
| Kralle (Finger) | `stl/kralle.stl` | 4 |
| Schieber | `stl/spule.stl` | 1 |
| Koppelstange | `stl/koppel.stl` | 1 |
| Anschlagring | `stl/anschlag.stl` | 1 |
| Elektronikträger | `stl/deck.stl` | 1 |
| Knopfschelle oben und unten | `stl/taster.stl`, `stl/knopf_unten.stl` (zusammen: `druck/knopfschelle.3mf`) | je 1 |
| Servo-Halteplatte | `stl/servo_halter.stl` (auch einzeln: `druck/servo_halteplatte.3mf`) | 1 |

Die einzelnen STL‑Dateien liegen ebenfalls schon in Drucklage. Alle Maße stehen als Parameter oben in `cad/greifer.scad` (kostenloses Programm OpenSCAD). Nach einer Änderung erzeugt `cad/export.sh` die STL‑Dateien und Bilder neu, danach `python3 cad/platten.py` die Druckdatei.

## 4. Einkaufsliste

Preise sind Richtwerte aus dem Gedächtnis, bitte beim Bestellen prüfen (z. B. Berrybase, Reichelt, Amazon).

| # | Bauteil | Stück | ca. € |
|---|---|---|---|
| 1 | Raspberry Pi **Pico** (ohne Stiftleisten) | 1 | 5 |
| 2 | Micro‑Servo **MG90S** (Metallgetriebe, 180°) | 2 (1 Ersatz) | 8 |
| 3 | LiPo‑Akku 1S 3,7 V, 500–600 mAh, **mit Schutzschaltung**, max. 36 × 30 × 6 mm (Typ 503035) | 1 | 7 |
| 4 | Lademodul **TP4056 mit USB‑C und Schutzschaltung** | 1 | 2 |
| 5 | **5‑V‑Step‑Up‑Wandler**, Festspannung, mind. 1 A (z. B. Pololu U3V12F5) | 1 | 5 |
| 6 | Mini‑Schiebeschalter (Typ SS12D00) | 1 | 1 |
| 7 | Metall-Einbautaster rund, 16 mm Gewinde, Schließer (vorhanden; mit RGB-Ring) | 1 | – |
| 8 | Elko 470 µF, mind. 10 V | 1 | 0,50 |
| 9 | Litze 2‑adrig, ca. 1 m (Tasterkabel) + dünne Schaltlitze | | 3 |
| 10 | Schrauben: 4× M3×25, 4× M3×8, 4× M3×10, 2× M2×8, 2× Mutter M3 (am günstigsten als Sortiment M2/M3) | | 8 |
| 11 | Kabelbinder 200 × 3,6 mm (Sattel) und 100 × 2,5 mm (Servo, Taster, Kabel) | je 10 | 3 |
| 12 | Schrumpfschlauch Ø 6–8 mm (Fingerspitzen), Moosgummi 2 mm, doppelseitiges Klebeband | | 3 |
| 13 | PLA‑Filament, ca. 165 g (eine 1‑kg‑Rolle reicht) | | 4 |
| | **Summe** | | **ca. 51** |

Dazu: Micro‑USB‑Kabel (Programmieren), USB‑C‑Kabel (Laden), Lötkolben, kleiner Kreuzschlitz und Inbus.

Warum diese Teile:
- **Pico statt „großem“ Pi:** sofort an, 3 g, braucht kaum Strom, 5 €.
- **MG90S statt SG90:** Metallgetriebe, überlebt auch ein Verklemmen.
- **Step‑Up auf 5 V:** der Servo läuft so mit voller Kraft, egal wie voll der Akku ist. Billige Alternative ist der einstellbare MT3608 (ca. 1,50 €); den musst du **vor dem Anschließen mit einem Multimeter auf 5,0 V drehen**, sonst zerstört er Servo und Pico.
- Keine Powerbank‑Platinen (IP5306 o. ä.) nehmen: die schalten bei kleinem Strom von selbst ab.

## 5. Verdrahtung

```
LiPo +  ─► TP4056 B+          TP4056 OUT+ ─► Schiebeschalter ─► Step-Up IN+
LiPo −  ─► TP4056 B−          TP4056 OUT− ───────────────────► Step-Up IN−

Step-Up OUT+ (5 V) ─┬─► Servo rot
                    ├─► Pico VSYS (Pin 39)
                    └─► Elko +
Step-Up OUT− (GND) ─┬─► Servo braun
                    ├─► Pico GND (Pin 38)
                    └─► Elko −  (Streifen am Elko = Minus)

Pico GP15 (Pin 20) ─► Servo orange (Signal)
Pico GP14 (Pin 19) ─► Taster ─► Pico GND (Pin 18)
```

- Beim Programmieren über USB den Schiebeschalter auf **Aus** stellen.
- LiPo nie kurzschließen, nicht unbeaufsichtigt laden, nicht anstechen.

### Variante: Seeed XIAO ESP32-C5 statt Pico

Der XIAO ESP32-C5 ist 21 × 17,8 mm groß und hat laut Seeed einen **eingebauten Akku-Lader** mit Schutzschaltung (Chip SGM40567). Das Lademodul TP4056 fällt damit weg: Der Akku wird über die USB-C-Buchse des XIAO geladen. Ein Step-Up ist nicht nötig.

![Anordnung auf dem Elektronikträger](bilder/10_elektronik_anordnung.png)

**Ohne Step-Up (so wird es gebaut):** Der Servo hängt direkt am Akku. Mit 3,7 bis 4,2 V läuft der MG90S etwas langsamer und schwächer als mit 5 V, für den Ball reicht das.

```
Akku + ─► Schiebeschalter ─┬─► XIAO BAT+   (Lötpads auf der Rückseite)
                           ├─► Servo rot
                           └─► Elko +
Akku − ────────────────────┬─► XIAO BAT−
                           ├─► Servo braun
                           └─► Elko −      (Seite mit dem Streifen)

XIAO D0 ─► Servo orange (Signal)
XIAO D1 ─► Taster ─► XIAO GND
```

- **Nichts an den 5V-Pin des XIAO anschließen.** Der hängt am Lader und ist nur für USB da.
- Der **Elko** ist Pflicht: Er puffert die Stromspitzen des Servos, sonst kann der XIAO beim Anfahren neu starten.
- Mehr Kraft gibt es später mit einem 5‑V‑Step‑Up (z. B. Pololu U3V12F5). Dann hängen Servo rot und Elko + an dessen Ausgang statt am Akku, der Rest bleibt gleich. Platz dafür ist auf dem Träger vorgesehen.
- **Laden:** Schalter auf **Ein** und USB-C einstecken. Beim XIAO leuchtet die Lade-LED.
- Programm: `firmware/ballgrip_xiao_c5/ballgrip_xiao_c5.ino` (Arduino IDE, Board „XIAO_ESP32C5“, Paket „esp32“ von Espressif ab 3.3.1).
- Die WLAN-Antenne wird nicht gebraucht. Abstecken oder ins Gehäuse legen.
- **Befestigung des XIAO:** mit doppelseitigem Klebeband auf den Träger, zwischen die kleine **Rückwand** und die beiden **Seitenführungen**. Die USB-C-Buchse zeigt in die Wandöffnung. Beim Einstecken des Kabels drückt der XIAO gegen die Rückwand und kann nicht nach hinten rutschen.
- **Vorher löten:** Die Akkukabel an die BAT-Pads auf der Rückseite löten, *bevor* der XIAO festgeklebt wird. Sie gehen durch den **Schlitz im Träger** direkt nach unten zum Akku. Das Antennenkabel läuft durch die Kerbe in der Rückwand.
- Die USB-C-Öffnung im Gehäuse ist 14 mm breit, damit auch dicke Stecker ganz hineingehen. Die zweite Öffnung daneben ist geschlossen.

![Träger mit Anschlägen für den XIAO](bilder/11_traeger_xiao.png)
- **Platz:** Oben auf dem Träger sind 9 mm Höhe frei (Bauteile höchstens 8 mm). Der Akku unter dem Träger liegt neben der Servo-Halteplatte und darf bis etwa 36 × 29 × 9 mm groß sein.

## 6. Zusammenbau

1. **Programm aufspielen:** MicroPython auf den Pico (Thonny), dann `firmware/main.py` als `main.py` speichern.
2. **Elektronik** nach Abschnitt 5 verlöten. Pico, Lademodul und Step‑Up mit Klebeband oben auf den Elektronikträger kleben (USB‑Buchsen zeigen zur selben Schmalseite), Akku auf die Unterseite.
3. **Servo vorbereiten:** einschalten (fährt auf „offen“). Servohorn so aufstecken, dass es etwa 30° von der Waagerechten zum Schieber hin zeigt, festschrauben. Horn hinter dem genutzten Loch (ca. 5,5 mm von der Achse) abschneiden.
4. **Antrieb vormontieren (außerhalb des Gehäuses):** Koppelstange mit je einer M2×8 an Servohorn und Schieber‑Lasche schrauben. Die Schrauben schneiden sich ihr Gewinde selbst, nur so fest, dass sich alles leicht dreht.
5. Kabelbinder durch den Schlitz im Servobett fädeln. Dann Servo samt Schieber von oben einsetzen: Servolaschen in die Nuten, Schieber in die runde Tasche. Kabelbinder schließen.
   **Servo-Halteplatte** quer über Servo und Laschen legen (Leiste nach unten zum Servo) und mit 2× M3×10 in die Pfosten schrauben. Sie drückt den Servo ins Bett, damit er sich beim Öffnen nicht heraushebelt.
6. **Finger einsetzen:** jeden Finger von außen in seinen Schlitz schieben, bis die Nase im Schieber sitzt. M3×25 durch den seitlichen Kanal eindrehen. Nur anlegen, nicht festziehen, der Finger muss frei schwingen.
7. Anschlagring unten aufkleben. Schrumpfschlauch auf die Fingerspitzen.
8. Elektronikträger auf die vier Auflagen legen. Den **Schiebeschalter in den Schalterkäfig schieben** (von der offenen Seite, bis zum Anschlag; der Hebel schaut durch den Schlitz). Tasterkabel durch die Kerbe führen, ein Stück Schaumstoff obenauf.
9. **Sattel befestigen:** Moosgummi in den Kanal kleben, Sattel auf die Rahmenspitze setzen und mit 3 Kabelbindern festziehen (Abschnitt 2).
10. Gehäuse über den Sattel schieben, 4× M3×8 seitlich in den Sattel drehen. Tasterhalter am Griff mit Kabelbindern befestigen, Kabel am Rahmen entlang mit Kabelbindern.
11. **Einstellen:** in `main.py` `WINKEL_AUF` und `WINKEL_ZU` in 5°‑Schritten anpassen, bis der Greifer den Ball sicher hält. Wenn der Servo im geschlossenen Zustand brummt, `WINKEL_ZU` ein paar Grad zurücknehmen. Läuft er falsch herum, die beiden Werte tauschen.

## 7. Schläger: Yonex Percept 97

Das Modell ist auf den **Yonex Percept 97** abgestimmt.

| Maß | Wert | Quelle |
|---|---|---|
| Rahmenhöhe (Beam) | 21 mm, gleich an Kopf, Herz und Schaft | Herstellerangabe |
| Schlagfläche | 97 sq in (626 cm²) | Herstellerangabe |
| Länge | 27 in (68,6 cm) | Herstellerangabe |
| Besaitung | 16 × 19 | Herstellerangabe |
| Kopfform | isometrisch (eckiger, flache Spitze) | Herstellerangabe |
| Kopfschutzband | ca. 2 mm (beidseitig zusammen) | geschätzt |
| Kopf außen | ca. 268 × 330 mm | geschätzt aus Fläche und Form |
| Krümmung der Spitze | Radius ca. 185 mm | geschätzt |

Yonex veröffentlicht die Außenmaße des Kopfes nicht. Der Sattelkanal hat deshalb **Radius 170 mm**, etwas stärker gekrümmt als die geschätzte Spitze. So liegt er an beiden Enden auf. Liegt der echte Radius irgendwo zwischen 150 und 260 mm, bleibt höchstens gut 1 mm Luft, die das Moosgummi ausgleicht. Der Kanal ist 23 mm breit, die Seitenwände reichen 6 mm herunter.

**Genau messen, falls es noch kippelt:** Schläger flach auf ein Blatt Papier legen, die Außenkontur der Spitze nachzeichnen und ein Foto mit Lineal schicken. Daraus lässt sich der Radius genau bestimmen und `tip_R`/`sad_R` in `cad/greifer.scad` anpassen.

## 8. Offene Punkte dieses Entwurfs

- **Optik:** Die Finger sind schon krallenförmig, das Gehäuse ist noch ein schlichter Kasten. Die Kralle/Blüte‑Form kommt im nächsten Schritt, wenn die Mechanik feststeht.
- **Passungen** (0,2–0,3 mm Spiel) hängen vom Drucker ab und müssen evtl. nachgestellt werden.
- **Kabelbinder** können sich in den ersten Tagen etwas setzen. Nach dem ersten Benutzen nachziehen.
- Die Fächer für die Platinen sind bewusst allgemein gehalten, weil die Modulgrößen je nach Händler abweichen.

## Nachrüsten: Servo-Halteplatte bei schon gedrucktem Gehäuse

Wer das Gehäuse schon ohne die Schraublöcher in den Pfosten gedruckt hat, muss es nicht neu drucken:
1. Servo einsetzen, Halteplatte auflegen (Leiste nach unten).
2. Die zwei Löcher der Platte als **Bohrschablone** nutzen: mit einem **2,5‑mm‑Bohrer** etwa 8 mm tief in die Pfosten bohren.
3. Platte mit 2× M3×10 festschrauben. Die Schrauben schneiden sich ihr Gewinde selbst.

Neu gedruckte Gehäuse (`druck/gehaeuse_mit_logo.3mf`, `druck/ballgreifer_druckplatte.3mf`) haben die Löcher schon.

## Knopfschelle am Schaft

Für den runden **Metall-Taster mit RGB-Ring** (vom Foto mit 1‑Euro‑Münze vermessen: Gewinde ca. 16 mm, Rand/Mutter ca. 22 mm, hinter der Platte ca. 19 mm plus 4 mm Lötfahnen).

Eine **zweiteilige Schelle um den Schaft** direkt über dem Griff („Viereckteil“). **Beide Hälften haben denselben Umriss**: eine Kappe über dem Schaft und daneben ein runder Topf für den Taster, geteilt in der Mitte. Der Knopf schaut oben bündig heraus, nur 2,5 mm über der Schaftfläche. Die obere Hälfte hat das Knopfloch, die untere an derselben Stelle ein Loch für Lötfahnen und Kabel.

Seitlich hat jede Hälfte ein rundes **Ohr**. Die Ohren treffen sich in der Mitte und werden auf beiden Seiten mit einer **kleinen Schraube M3×10 und Mutter** zusammengezogen: der Schraubenkopf versenkt sich von oben in einem Schacht, die Mutter steckt unten in einem Sechskantschacht. Zwischen den Hälften bleiben 1,5 mm Fuge, damit die Schelle beim Anziehen klemmt.

![Knopfschelle](bilder/13_knopfhalter.png)

1. Taster von oben in die obere Hälfte stecken, von unten mit seiner Mutter festdrehen. Kabel an die **zwei goldenen Fahnen** löten (eine an D1, eine an GND vom XIAO). C, R, G, B bleiben frei.
2. Zwei **M3‑Muttern** von unten in die Sechskantschächte der unteren Hälfte schieben, bis sie anstoßen. Beide Hälften um den Schaft legen.
3. In beide Ohren von oben eine **Schraube M3×10** stecken und gleichmäßig anziehen.
4. Das Kabel läuft durch das Loch in der unteren Hälfte heraus und am Rahmen entlang zum Gehäuse.
5. Druck: beide Hälften mit der **großen Außenfläche nach unten** aufs Bett, so liegen sie auch in der Datei. Keine Stützen, keine Brücken.

**Maße zum Nachprüfen:** Der Schaft ist mit **26 × 21 mm** (Breite in der Saitenebene × Dicke) angenommen; Yonex gibt nur die 21 mm Dicke an. Bitte die Breite an der Stelle messen. Weicht sie ab, `schaft_w` in `cad/greifer.scad` ändern. Wackelt die Schelle trotz angezogener Schrauben, ein Stück Gummi oder Moosgummi unterlegen.

## Schalterkäfig

Der Schiebeschalter (SS12D00) sitzt in einem **Käfig**, der direkt ins Gehäuse gedruckt ist: zwei Führungen, eine Rückwand mit Schlitz für die drei Beinchen und ein Anschlag. Den Schalter vor dem Aufsetzen des Sattels von der offenen Seite einschieben, bis er am Anschlag sitzt; der Hebel gleitet dabei in den Schlitz der Wand. Der Sattel hält ihn danach drin, Kleber ist nicht nötig. Die Kabel vorher an die Beinchen löten.

![Schalterkäfig](bilder/14_schalterkaefig.png)

Maße für den SS12D00: Körper 8,6 × 3,6 × 3,6 mm. Ist dein Schalter anders, in `cad/greifer.scad` unter „Schalterkaefig“ `sw_L`, `sw_H` und `sw_T` anpassen.
