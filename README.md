# Ballgreifer für die Tennisschläger-Spitze

Kunstprojekt: ein 4‑Finger‑Greifer, der an der Schlägerspitze mit eingespannt wird und per Tastendruck einen Tennisball greift.

- **[BAUPLAN.md](BAUPLAN.md)** – Funktionsprinzip, Druckteile, Einkaufsliste, Verdrahtung, Zusammenbau
- `cad/greifer.scad` – parametrisches 3D‑Modell (OpenSCAD)
- `druck/` – **druckfertige 3MF‑Datei** für den Slicer, alle Teile in PLA auf einer Platte
- `stl/` – Einzelteile als STL, in Drucklage
- `firmware/main.py` – Steuerprogramm für den Raspberry Pi Pico (MicroPython)
- `bilder/` – Vorschaubilder
- `viewer/` – interaktive 3D-Ansicht mit nummerierten Teilen und Zusammenbau-Schritten (`build.py` erzeugt `ballgreifer_3d.html` aus dem Modell)
- **[ANLEITUNG_PC_VERBINDEN.md](ANLEITUNG_PC_VERBINDEN.md)** – XIAO am PC programmieren, mit Auftrag zum Weitergeben an Claude
