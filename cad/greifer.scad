// =====================================================================
//  Ballgreifer fuer die Tennisschlaeger-Spitze  -  Entwurf v0.1
//  Parametrisches OpenSCAD-Modell (alle Masse in mm)
//
//  Koordinaten:  z = Schlaegerachse, +z zeigt vom Schlaeger zum Ball
//                x = entlang des Rahmens (in der Saitenebene)
//                y = senkrecht zur Saitenebene
//  z = 0 ist die Unterseite der Greiferbasis (dort sitzt der Anschlagring).
// =====================================================================

/* [Ansicht] */
// assembly | sattel | gehaeuse | kralle | spule | anschlag | deck | koppel | taster
part      = "assembly";
open_deg  = 0;      // 0 = geschlossen, 20 = offen
show_ball = true;
section   = false;  // Schnittansicht (nur assembly)

/* [Schlaeger: Yonex Percept 97] */
// Herstellerangaben: Beam 21 mm (Kopf, Herz, Schaft), 97 sq in (626 cm2), 27 in, 16x19, isometrischer Kopf.
// Kopf-Aussenmasse und Spitzenradius veroeffentlicht Yonex nicht: geschaetzt aus Flaeche und Kopfform.
frame_beam    = 21;    // Rahmenhoehe senkrecht zur Saitenebene (Yonex: 21 mm)
bumper_extra  = 2;     // Zugabe fuer Kopfschutzband (gesamt, beide Seiten), geschaetzt
frame_depth   = 12;    // Rahmenbreite in der Saitenebene, geschaetzt
tip_R         = 185;   // Aussenradius an der Spitze: isometrischer (eckiger) Kopf ist flach, geschaetzt

/* [Ball] */
ball_r = 33.5;         // Tennisball 65,4 - 68,6 mm Durchmesser

/* [Greifer] */
pivot_R   = 26;        // Abstand Fingergelenk von der Mittelachse
pivot_z   = -11;
arm_len   = 16;        // Innenhebel (Gelenk -> Nase)
arm_h     = 3.6;
nose_d    = 4.6;
hub_r     = 4.5;
finger_w  = 8;
swing     = 20;        // Oeffnungswinkel der Finger
ring_h    = 6;         // Anschlagring
ball_top  = 2;         // z der Balloberkante bei Anschlag
zc        = ball_top + ball_r;

/* [Schieber] */
sp_r        = 13.1;
slot_h      = 4.9;
sp_flange   = 2.2;
sp_h        = slot_h + 2*sp_flange;
sp_slot_w   = finger_w + 0.7;
sp_slot_in  = 7.0;
lug_t       = 2.4;
lug_h       = 7.2;
lug_hole    = 4.0;     // Lochabstand ueber Schieber-Oberkante
lug_x1      = 2.0;     // Aussenflaeche der Lasche (= Aussenflaeche Servohorn)

/* [Gehaeuse] */
wall     = 2.4;
box_w    = 72;         // x
box_d    = 46.1;       // y
box_r    = 4;
base_d   = 64;         // Basis ist in y breiter (Fingergelenke)
base_r   = 10;
base_h   = 19;
cham     = 6;
floor_t  = 2.0;
pocket_r = 13.5;
slot_w   = finger_w + 0.6;
slot_top = -16.2;
in_w     = box_w - 2*wall;
in_d     = box_d - 2*wall;

/* [Servo MG90S] */
sv_L = 22.8; sv_W = 12.2; sv_H = 22.7; sv_off = 6.1;
sv_tab_span = 32.3; sv_tab_z0 = 16; sv_tab_t = 2.5;
horn_R  = 5.5;         // genutztes Loch im Servohorn (Abstand von der Achse)
link_L  = 22;          // Koppelstange Loch-Loch
x_b     = lug_x1 - 34; // Servo-Boden (x), Horn-Aussenflaeche liegt 34 mm darueber
y_s     = -5;
z_s     = pivot_z - sp_h/2 - lug_hole - link_L;   // Servoachse

/* [Elektronik-Ebene / Sattel] */
z_deck0  = -58;        // Auflage Elektroniktraeger
deck_t   = 2;
z_sf     = -69;        // Sattel-Flachseite = Oberkante Stirnwaende
z_skirt  = -81;        // Ende der Seitenschuerzen
z_scr    = -75;        // Schrauben Schuerze -> Sattel
scr_x    = 20;
sad_len  = box_w;
sad_w    = in_d - 0.3;
sad_R    = 170;        // Kanalradius fuer die flache Yonex-Spitze: etwas kruemmer als die Spitze -> liegt an beiden Enden auf
ch_w     = 23;         // Kanalbreite = Rahmen 21 mm + Kopfschutzband: Rahmen sitzt ohne Spiel (mit passprobe pruefen)
wall_d   = 6;          // Seitenwaende reichen 6 mm am Rahmen herunter (Rahmen ca. 12 mm): Kabelbinder greifen darunter
sad_t0   = 5;          // Materialstaerke ueber dem Kanal in der Mitte
sad_h    = 24;         // Gesamthoehe des Sattels
tie_x    = [-28, 0, 28]; // Kabelbinder-Positionen
tie_w    = 5.2;        // Nutbreite (Kabelbinder bis 4,8 mm breit)
tie_d    = 1.8;        // Nuttiefe an den Seiten (Binder laufen unter den Gehaeuse-Schuerzen)
tie_top  = 1.4;        // Nuttiefe oben
tie_t    = 1.3;        // Kabelbinder-Dicke (nur Darstellung)
core_d   = 2.8;        // Kernloch fuer M3-Schrauben direkt ins PLA
// Lage des Rahmens im Kanal: dort, wo die Kanalbreite der Rahmenhoehe entspricht, Auflage an den Sattelenden
zc_s     = z_sf - sad_t0 - sad_R;
r_bot    = sad_R - wall_d;                                         // Unterkante der Seitenwaende (folgt der Kruemmung)
zcf      = zc_s + sqrt(pow(sad_R, 2) - pow(sad_len/2, 2)) - sqrt(pow(tip_R, 2) - pow(sad_len/2, 2));
frame_top_z = zcf + tip_R;

/* [Schalterkaefig] */
sw_L   = 8.6;          // Schiebeschalter SS12D00: Koerperlaenge (quer, y)
sw_H   = 3.6;          // Koerperhoehe (z)
sw_T   = 3.6;          // Koerpertiefe (von der Wand nach innen, x)
sw_y   = -5.1;         // Mitte des Schalters
sw_z   = -64.5;
sw_hebel = 5;          // Fensterbreite fuer den Hebel (Hebel + Schiebeweg)
sw_pins  = 7;          // Schlitz fuer die 3 Beinchen in der Rueckwand
kf_x0  = -in_w/2;                      // Wand innen
kf_x1  = kf_x0 + sw_T + 0.3;           // Rueckseite des Schalters
kf_y0  = sw_y - sw_L/2 - 0.25;         // Fuehrungen innen
kf_y1  = sw_y + sw_L/2 + 0.25;
kf_zs  = sw_z + sw_H/2 + 0.2;          // Anschlag (Richtung Krallen)
kf_ze  = z_sf + 0.5;                   // offenes Ende (Sattel-Seite), Sattel haelt den Schalter

/* [Servo-Halteplatte] */
sh_t   = 2.5;          // Dicke der Halteplatte
sh_x0  = -19.5;        // liegt genau auf den beiden Pfosten
sh_x1  = -10;
sh_xs  = (sh_x0 + sh_x1) / 2;
sh_ys  = [-18.5, 18.8];  // Schrauben M3x10, dort sind die Pfosten massiv (neben den Laschen-Nuten)

/* [Logo-Gravur auf der grossen Gehaeuseseite] */
logo_on    = true;
logo_tiefe = 1.0;      // 5 Schichten a 0,2 mm; Wand bleibt 1,4 mm
logo_zc    = -44;      // Mitte der Gravur (Wand reicht von -69 bis -19)

$fn = 48;
eps = 0.05;
include <logo_gravur.scad>

// ---------------------------------------------------------------- Helfer
module zbox(x0,x1,y0,y1,z0,z1) translate([min(x0,x1),min(y0,y1),min(z0,z1)]) cube([abs(x1-x0),abs(y1-y0),abs(z1-z0)]);
module rrect(w,d,r) hull() for(sx=[-1,1], sy=[-1,1]) translate([sx*(w/2-r), sy*(d/2-r)]) circle(r=r);
module chain(p) for(i=[0:len(p)-2]) hull(){
    translate([p[i][0],p[i][1]]) circle(r=p[i][2]);
    translate([p[i+1][0],p[i+1][1]]) circle(r=p[i+1][2]);
}

// ---------------------------------------------------------------- Kralle
// Profil in der (r,z)-Ebene, geschlossene Stellung
rr_tab  = [[-35,1.3],[-28,2.1],[-18,2.8],[-5,3.4],[10,3.8],[25,4.0],[40,4.0]];
gap_tab = [[-35,0],[-28,0],[-18,0.6],[-5,1.0],[40,1.0]];
arc_pts = [for(a=[40:-2.5:-35]) let(rr=lookup(a,rr_tab), g=lookup(a,gap_tab), rho=ball_r+g+rr)
            [rho*cos(a), zc - rho*sin(a), rr]];
body_pts = concat([[pivot_R, pivot_z, hub_r],[29.5, 1, 4.2]], arc_pts);
P  = [pivot_R, pivot_z];
N0 = P + [-arm_len*cos(swing/2), -arm_len*sin(swing/2)];

module kralle_2d() difference(){
    union(){
        chain(body_pts);
        hull(){ translate(P) circle(d=arm_h); translate(N0) circle(d=arm_h); }
        translate(N0) circle(d=nose_d);
        translate(P) circle(r=hub_r);
    }
    translate(P) circle(d=3.3);
}
// Druckteil: flach liegend
module kralle_print() linear_extrude(finger_w) kralle_2d();
// eingebaut, Finger in +x-Richtung, um theta geoeffnet
module kralle(theta=0) rotate([90,0,0]) linear_extrude(finger_w, center=true)
    translate(P) rotate(-theta) translate(-P) kralle_2d();

// ---------------------------------------------------------------- Schieber
module spule() difference(){
    union(){
        translate([0,0,-sp_h/2]) cylinder(r=sp_r, h=sp_h, $fn=72);
        translate([lug_x1-lug_t, -4, -sp_h/2-lug_h]) cube([lug_t, 8, lug_h+eps]);
    }
    for(k=[0:3]) rotate([0,0,90*k])
        translate([sp_slot_in, -sp_slot_w/2, -slot_h/2]) cube([20, sp_slot_w, slot_h]);
    translate([lug_x1-lug_t-1, 0, -sp_h/2-lug_hole]) rotate([0,90,0]) cylinder(d=1.7, h=lug_t+2, $fn=20);
}

// ---------------------------------------------------------------- Koppelstange
module koppel() difference(){
    hull(){ cylinder(d=7,h=2.5); translate([link_L,0,0]) cylinder(d=7,h=2.5); }
    translate([0,0,-1]) cylinder(d=2.3,h=5,$fn=20);
    translate([link_L,0,-1]) cylinder(d=2.3,h=5,$fn=20);
}

// ---------------------------------------------------------------- Anschlagring
module anschlag() difference(){
    cylinder(d=34, h=ring_h, $fn=72);
    translate([0,0,-1]) cylinder(d=20, h=ring_h+2, $fn=72);
    translate([0,0,zc]) sphere(r=ball_r+0.2, $fn=96);
}

// ---------------------------------------------------------------- Gehaeuse
module ledge(sx,sy,lw=6) hull(){
    translate([sx*(in_w/2-lw/2), sy*(in_d/2-lw/2), z_deck0+0.01]) cube([lw,lw,0.02], center=true);
    translate([sx*(in_w/2-0.01), sy*(in_d/2-0.01), z_deck0+lw]) cube(0.02, center=true);
    translate([sx*(in_w/2-0.01), sy*(in_d/2-lw+0.01), z_deck0+0.01]) cube(0.02, center=true);
    translate([sx*(in_w/2-lw+0.01), sy*(in_d/2-0.01), z_deck0+0.01]) cube(0.02, center=true);
}

module gehaeuse_shell() {
    difference(){
        union(){
            // Basis mit Fase zum Kasten
            hull(){
                translate([0,0,-base_h+cham]) linear_extrude(base_h-cham) rrect(box_w, base_d, base_r);
                translate([0,0,-base_h]) linear_extrude(0.01) rrect(box_w, box_d, box_r);
            }
            // Kasten
            translate([0,0,z_sf]) linear_extrude(-z_sf-base_h+eps) rrect(box_w, box_d, box_r);
            // Seitenschuerzen (greifen ueber den Sattel)
            difference(){
                translate([0,0,z_skirt]) linear_extrude(z_sf-z_skirt+eps) rrect(box_w, box_d, box_r);
                zbox(-box_w, box_w, -in_d/2, in_d/2, z_skirt-1, z_sf+1);
            }
        }
        // Innenraum
        translate([0,0,z_sf-1]) linear_extrude(-z_sf-base_h+1) rrect(in_w, in_d, box_r-wall);
    }
}

module gehaeuse_internals() {
    zl = z_s + sv_W/2;                     // Servo-Auflage
    // Servobett
    zbox(-in_w/2-eps, -14.5, y_s-sv_off, y_s-sv_off+sv_L, zl, -base_h+eps);
    // Pfosten mit Nuten fuer die Servolaschen
    zbox(-19.5, -10, -in_d/2-eps, y_s-sv_off-0.2, z_s-sv_W/2, -base_h+eps);
    zbox(-19.5, -10, y_s-sv_off+sv_L+0.2, in_d/2+eps, z_s-sv_W/2, -base_h+eps);
    // Kaefig fuer den Schiebeschalter (von der Sattel-Seite einschieben)
    schalter_kaefig();
    // Auflagen fuer den Elektroniktraeger
    for(sx=[-1,1], sy=[-1,1]) ledge(sx,sy);
}

module schalter_kaefig() {
    for(y=[[kf_y0-2, kf_y0], [kf_y1, kf_y1+2]]) {
        zbox(kf_x0-eps, kf_x1+2, y[0], y[1], kf_ze, kf_zs+1);                              // Fuehrungen
        hull(){ zbox(kf_x0-eps, kf_x0+0.01, y[0], y[1], kf_zs+1-eps, kf_zs+1+kf_x1+2-kf_x0);  // 45-Grad-Stuetze zur Wand
                zbox(kf_x0-eps, kf_x1+2, y[0], y[1], kf_zs+1-eps, kf_zs+1); }
    }
    difference(){
        zbox(kf_x1, kf_x1+2, kf_y0-eps, kf_y1+eps, kf_ze, kf_zs+1);                            // Rueckwand
        zbox(kf_x1-1, kf_x1+3, sw_y-sw_pins/2, sw_y+sw_pins/2, kf_ze-1, sw_z+1.5);              // Schlitz fuer die Beinchen
    }
    hull(){ zbox(kf_x0-eps, kf_x0+0.01, kf_y0-eps, kf_y1+eps, kf_zs, kf_zs+2.4);               // Anschlag, schraeg zur Wand
            zbox(kf_x0-eps, kf_x0+2.4, kf_y0-eps, kf_y1+eps, kf_zs, kf_zs+0.01); }
}

module pin_cut() translate([pivot_R,0,pivot_z]) rotate([-90,0,0]) {
    translate([0,0,-slot_w/2-12]) cylinder(d=core_d, h=12+eps, $fn=20); // Gewinde in Kunststoff
    translate([0,0,-slot_w/2]) cylinder(d=3.3, h=slot_w/2+10, $fn=20); // Durchgang
    translate([0,0,10]) cylinder(d=6.4, h=40, $fn=28);                 // Kanal fuer Schraubenkopf
}

module gehaeuse() difference(){
    union(){ gehaeuse_shell(); gehaeuse_internals(); }
    // Tasche fuer den Schieber
    translate([0,0,-base_h-1]) cylinder(r=pocket_r, h=base_h-floor_t+1, $fn=72);
    // Fingerschlitze + Gelenkbolzen
    for(k=[0:3]) rotate([0,0,90*k]) {
        zbox(12, 60, -slot_w/2, slot_w/2, slot_top, 1);
        pin_cut();
    }
    // Nuten fuer Servolaschen
    zbox(x_b+sv_tab_z0-0.25, x_b+sv_tab_z0+sv_tab_t+0.25,
         y_s-sv_off+sv_L/2-sv_tab_span/2-0.5, y_s-sv_off+sv_L/2+sv_tab_span/2+0.5,
         z_s-sv_W/2-1, z_s+sv_W/2);
    // Schlitz fuer Kabelbinder (haelt den Servo)
    zbox(-27, -23.5, y_s-sv_off-1, y_s-sv_off+sv_L+1, z_s+sv_W/2+2, z_s+sv_W/2+4);
    // Kernloecher in den Pfosten fuer die Servo-Halteplatte (M3 direkt ins PLA)
    for(y=sh_ys) translate([sh_xs, y, z_s-sv_W/2-eps]) cylinder(d=core_d, h=9, $fn=20);
    // USB-C-Oeffnung fuer den XIAO (+x), 14 mm breit fuer dicke Stecker
    zbox(in_w/2-1, box_w/2+1, xiao_y-7, xiao_y+7, z_sf-1, -59.5);
    // Schiebeschalter: Fenster fuer den Hebel, zur Sattel-Seite offen (Schalter wird eingeschoben)
    zbox(-box_w/2-1, -in_w/2+1, sw_y-sw_hebel/2, sw_y+sw_hebel/2, z_sf-1, sw_z+sw_H/2-0.3);
    // Kabelausgang (-x)
    zbox(-box_w/2-1, -in_w/2+1, 14.5, 18, z_sf-1, -65);   // Kabelausgang Taster (Ecke weg von der Logo-Seite)
    // Schrauben Schuerze -> Sattel
    for(sx=[-1,1]) translate([sx*scr_x, 0, z_scr]) rotate([90,0,0]) cylinder(d=3.4, h=box_d+2, center=true, $fn=20);
    // Logo auf der Seite -y, aufrecht lesbar, wenn die Schlaegerspitze nach unten zeigt
    if(logo_on) logo_cut();
}
module logo_cut() multmatrix([[-1,0,0,0],[0,0,-1,-box_d/2+logo_tiefe],[0,-1,0,logo_zc],[0,0,0,1]])
    linear_extrude(logo_tiefe+1) logo_2d();

// ---------------------------------------------------------------- Sattel
// Kanalquerschnitt (r = Abstand vom Kruemmungsmittelpunkt, h = quer zur Saitenebene)
// Querschnitte (r = Abstand vom Kruemmungsmittelpunkt, h = quer zur Saitenebene)
module kanal_2d() let(c=ch_w/2) polygon([[sad_R, -c], [r_bot+1.2, -c], [r_bot-0.2, -c-1.4], [r_bot-20, -c-1.4],
                                          [r_bot-20, c+1.4], [r_bot-0.2, c+1.4], [r_bot+1.2, c], [sad_R, c]]);
module koerper_2d() polygon([[r_bot, -sad_w/2+1.5], [r_bot+1.5, -sad_w/2], [sad_R+40, -sad_w/2],
                             [sad_R+40, sad_w/2], [r_bot+1.5, sad_w/2], [r_bot, sad_w/2-1.5]]);
module bogen(angle=60) translate([0,0,zc_s]) rotate([90,0,0]) rotate([0,0,90-angle/2]) rotate_extrude(angle=angle, $fn=360) children();
module sattel() difference(){
    // Koerper: oben flach (Gehaeuse sitzt drauf), unten der Spitze folgend, Aussenkanten gefast
    intersection(){
        zbox(-sad_len/2, sad_len/2, -sad_w/2, sad_w/2, z_sf-sad_h, z_sf);
        bogen() koerper_2d();
    }
    // Rahmenkanal: gerade Waende, so breit wie der Rahmen, unten kleine Einfuehrschraege
    bogen() kanal_2d();
    // Kabelbinder-Nuten: oben quer, an beiden Seiten hinunter
    for(x=tie_x) {
        zbox(x-tie_w/2, x+tie_w/2, -sad_w, sad_w, z_sf-tie_top, z_sf+1);
        for(sy=[-1,1]) zbox(x-tie_w/2, x+tie_w/2, sy*(sad_w/2-tie_d), sy*(sad_w/2+1), z_sf-sad_h-1, z_sf+1);
    }
    // Kernloecher fuer die Sattelschrauben (M3 direkt ins PLA, keine Muttern)
    for(sx=[-1,1], sy=[-1,1]) translate([sx*scr_x, sy*sad_w/2, z_scr]) rotate([90,0,0]) cylinder(d=core_d, h=14, center=true, $fn=20);
}

// ---------------------------------------------------------------- Servo-Halteplatte
// Bruecke quer ueber Servo und Laschen, liegt auf beiden Pfosten, 2 Schrauben M3x10
module servo_halter() difference(){
    hull() for(y=[-in_d/2+0.6, in_d/2-0.6]) translate([0, y, 0])
        zbox(sh_x0+0.3, sh_x1-0.3, -0.6, 0.6, z_s-sv_W/2-sh_t, z_s-sv_W/2);
    for(y=sh_ys) translate([sh_xs, y, z_s-sv_W/2-sh_t-1]) cylinder(d=3.4, h=sh_t+2, $fn=20);
}
// Druckleiste unter der Platte: 0,4 mm Uebermass, damit die Platte den Servo festklemmt
module servo_halter_komplett() union(){
    servo_halter();
    zbox(sh_x0+1, sh_x1-1, y_s-sv_off+0.5, y_s-sv_off+sv_L-0.5, z_s-sv_W/2-eps, z_s-sv_W/2+0.4);
}

// ---------------------------------------------------------------- Kabelbinder (Darstellung)
module binder() for(x=tie_x) {
    yo = sad_w/2 - tie_d + 0.15 + tie_t/2;                      // Mitte des Binders in der Seitennut
    zt = z_sf - tie_top + tie_t/2 + 0.05;                       // oben in der Quernut
    zb = zc_s + sqrt(pow(r_bot, 2) - x*x) - tie_t/2 - 0.4;      // unter der Unterkante der Seitenwand
    zi = zcf + sqrt(pow(tip_R - frame_depth, 2) - pow(abs(x)+2.5, 2)) - 0.4 - tie_t/2;   // unter der Rahmen-Innenseite
    hw = (frame_beam + bumper_extra)/2;
    pts = [[-yo, zt], [yo, zt], [yo, zb], [yo-1.5, min(zb, zi)], [hw, min(zb, zi)], [-hw, min(zb, zi)], [-yo+1.5, min(zb, zi)], [-yo, zb], [-yo, zt]];
    for(i=[0:len(pts)-2]) hull() for(q=[pts[i], pts[i+1]]) translate([x, q[0], q[1]]) cube([4.6, tie_t, tie_t], center=true);
}

// ---------------------------------------------------------------- Elektroniktraeger
// XIAO ESP32-C5 (21 x 17,8 mm): liegt mit der USB-C-Buchse an der +x-Wand
xiao_L = 21;  xiao_B = 17.8;
xiao_x1 = in_w/2 - 0.3;               // Vorderkante an der Gehaeusewand
xiao_x0 = xiao_x1 - xiao_L;           // Hinterkante
xiao_y  = -9.9;                       // Mitte quer
xiao_anschlag_h = 3;                  // Hoehe der Anschlaege (Klebeband ~1 mm + Platine 1 mm + Luft)

module deck() difference(){
    union(){
        translate([0,0,z_deck0-deck_t]) linear_extrude(deck_t) rrect(in_w-0.6, in_d-0.5, 2);
        // Anschlaege fuer den XIAO (Seite zum Sattel hin, also -z)
        zt = z_deck0-deck_t;
        zbox(xiao_x0-1.8, xiao_x0-0.3, xiao_y-xiao_B/2-1.3, xiao_y+xiao_B/2+1.3, zt-xiao_anschlag_h, zt+eps); // Rueckwand
        for(sy=[-1,1]) zbox(xiao_x0-0.3, xiao_x0+2.5, xiao_y+sy*(xiao_B/2+0.3), xiao_y+sy*(xiao_B/2+1.3), zt-xiao_anschlag_h, zt+eps); // Seitenfuehrungen
    }
    zbox(-31, -20, -in_d/2-1, -in_d/2+5, z_deck0-deck_t-1, z_deck0+1);   // Kabeldurchfuehrung
    zbox(-10, 0, in_d/2-4, in_d/2+1, z_deck0-deck_t-1, z_deck0+1);
    // Aussparung fuer den Schalterkaefig
    zbox(-in_w, kf_x1+2.6, kf_y0-2.6, kf_y1+2.6, z_deck0-deck_t-1, z_deck0+1);
    // Kerbe in der Rueckwand fuer das Antennenkabel
    zbox(xiao_x0-3, xiao_x0, xiao_y-2.5, xiao_y+2.5, z_deck0-deck_t-xiao_anschlag_h-1, z_deck0-deck_t+eps);
    // Schlitz unter dem XIAO fuer die Akkukabel (BAT-Pads auf der Rueckseite)
    zbox(xiao_x0+5, xiao_x0+15, xiao_y-3, xiao_y+3, z_deck0-deck_t-1, z_deck0+1);
}

// ---------------------------------------------------------------- Tasterhalter (am Griff)
// Knopfschelle am Schaft (Viereckteil zwischen Griff und Herz) fuer den runden Metall-Taster
// Lokale Koordinaten: Schaftachse = x, Schaftbreite (in der Saitenebene) = y, Schaftdicke (Beam) = z
// Der Taster sitzt in einem Topf NEBEN dem Schaft, Knopf oben bündig: nur 2,5 mm ueber der Schaftflaeche.
/* [Knopfschelle] */
knopf_d      = 16;     // Gewinde des Tasters (vom Foto mit 1-Euro-Muenze: ca. 16 mm)
knopf_mutter = 22;     // Innendurchmesser des Topfs: Platz fuer Mutter und Rand (ca. 22 mm)
knopf_platte = 2;      // Wand ueber Schaft und Topf, Taster wird mit seiner Mutter von unten festgezogen
schaft_w     = 26;     // Schaftbreite in der Saitenebene (geschaetzt, bitte messen)
schaft_h     = 21;     // Schaftdicke quer zur Saitenebene (Yonex: 21 mm)
schaft_r     = 5;      // Eckenradius des Schafts
ks_t   = 2;                         // Wandstaerke
ks_L   = knopf_mutter + 2*ks_t;     // Laenge entlang des Schafts (= Topfdurchmesser)
ks_g   = 0.5;                       // halbe Fuge: zwischen den Haelften bleibt 1 mm, die Schrauben ziehen die Schelle fest
ks_y1  = schaft_w/2 + 0.3;          // Innenkante Schaftkanal
ks_yp  = ks_y1 + 1.5 + knopf_mutter/2; // Mitte des Tasters
ks_rp  = knopf_mutter/2 + ks_t;        // Aussenradius Topf
ks_z0  = -schaft_h/2;  ks_z1 = schaft_h/2;
ks_lt  = 2.6;                        // Dicke einer Lasche an der Fuge
ks_lr  = 3.2;                        // Laschenradius (M2)
ks_ys  = [-(ks_y1 + ks_t + ks_lr), ks_yp + ks_rp + ks_lr - 0.6];   // Schrauben M2x8 (wie Koppelstange): je eine Lasche pro Seite
kh_top = ks_z1 + knopf_platte;      // Oberkante (fuer die 3D-Ansicht)

module schaft_2d(extra=0) offset(r=schaft_r+extra) square([schaft_w-2*schaft_r, schaft_h-2*schaft_r], center=true);
module schaft_kanal(extra=0.3) rotate([0,90,0]) rotate([0,0,90]) linear_extrude(ks_L+2, center=true) schaft_2d(extra);

// Umriss von oben: Kappe ueber dem Schaft + Topf daneben, Ecken gerundet
module ks_umriss() offset(r=2, $fn=24) offset(delta=-2) hull(){
    translate([-ks_L/2, -(ks_y1+ks_t)]) square([ks_L, ks_y1+ks_t+ks_yp]);
    translate([0,ks_yp]) circle(r=ks_rp, $fn=96);
}
module ks_lasche(y) hull(){ translate([0,y]) circle(r=ks_lr, $fn=32); translate([0, y-sign(y)*(ks_lr+1)]) square([2*ks_lr,1], center=true); }
// kleine Lasche an der Fuge, darueber eine 45-Grad-Schraege zur Wand (druckt ohne Stuetze)
module ks_ohr(y) hull(){
    translate([0,0,ks_g]) linear_extrude(ks_lt) ks_lasche(y);
    translate([0, y-sign(y)*(ks_lr+0.5), ks_g]) linear_extrude(ks_lt+2*ks_lr) square([2*ks_lr,1], center=true);
}

// Eine Haelfte (z > 0). Oben und unten haben denselben Umriss, oben mit Knopfloch, unten mit Kabelloch und Muttern.
module ks_haelfte(oben) difference(){
    union(){
        translate([0,0,ks_g]) linear_extrude(kh_top-ks_g) ks_umriss();
        for(y=ks_ys) ks_ohr(y);
    }
    schaft_kanal();
    translate([0,ks_yp,-1]) cylinder(d=knopf_mutter, h=ks_z1+1, $fn=96);                                 // Topf innen
    translate([0,ks_yp,ks_z1-1]) cylinder(d=oben ? knopf_d+0.4 : 14, h=knopf_platte+2, $fn=96);         // Knopfloch / Kabelloch
    for(y=ks_ys) {
        translate([0,y,-1]) cylinder(d=2.4, h=kh_top+2, $fn=16);                                         // Schraube M2
        if(oben)  translate([0,y,ks_g+ks_lt]) cylinder(d=4.4, h=kh_top, $fn=24);                        // Schacht fuer den Schraubenkopf
        else      translate([0,y,ks_g+1.2]) cylinder(d=4.9, h=kh_top, $fn=6);                           // Sechskant fuer die Mutter M2
    }
}
module knopfschelle_oben()  ks_haelfte(true);
module knopfschelle_unten() mirror([0,0,1]) ks_haelfte(false);
module taster() { knopfschelle_oben(); knopfschelle_unten(); }   // fuer die 3D-Ansicht

// Lochprobe: drei Loecher 16 / 19 / 22 mm
module lochprobe() difference(){
    zbox(0, 84, 0, 30, 0, knopf_platte);
    for(i=[0:2]) translate([14 + i*28, 15, -1]) cylinder(d=[16,19,22][i]+0.4, h=knopf_platte+2, $fn=96);
}

// ---------------------------------------------------------------- Dummies fuer die Montageansicht
module servo_dummy() multmatrix([[0,0,1,x_b],[1,0,0,y_s],[0,1,0,z_s],[0,0,0,1]]) {
    color("RoyalBlue") {
        translate([-sv_off,-sv_W/2,0]) cube([sv_L,sv_W,sv_H]);
        translate([sv_L/2-sv_off-sv_tab_span/2,-sv_W/2,sv_tab_z0]) cube([sv_tab_span,sv_W,sv_tab_t]);
        cylinder(d=11.8,h=28.5);
    }
    color("Gold") cylinder(d=4.8,h=32);
}
function clamp(v) = max(-1,min(1,v));
module antrieb(theta) {
    zsp = pivot_z + arm_len*sin(theta - swing/2);
    zl  = zsp - sp_h/2 - lug_hole;
    phi = asin(clamp((z_s - (zl - link_L))/horn_R));
    py  = y_s + horn_R*cos(phi);  pz = z_s - horn_R*sin(phi);
    color("Orange") translate([0,0,zsp]) spule();
    // Servohorn
    color("White") hull(){
        translate([lug_x1-1.6, y_s, z_s]) rotate([0,90,0]) cylinder(d=7,h=1.6);
        translate([lug_x1-1.6, y_s+12*cos(phi), z_s-12*sin(phi)]) rotate([0,90,0]) cylinder(d=4,h=1.6);
    }
    // Koppelstange
    color("Crimson") hull(){
        translate([lug_x1, py, pz]) rotate([0,90,0]) cylinder(d=7,h=2.5);
        translate([lug_x1, 0, zl]) rotate([0,90,0]) cylinder(d=7,h=2.5);
    }
}
module elektronik_dummy() {
    color("Silver")      zbox(-9,27,-14.5,14.5, z_deck0, z_deck0+6);              // Akku (unter dem Traeger, neben der Servo-Halteplatte)
    color("#202024")     zbox(xiao_x0,xiao_x1,xiao_y-xiao_B/2,xiao_y+xiao_B/2, -62,-61); // Seeed XIAO ESP32-C5 auf 1 mm Klebeband
    color("LightGray")   zbox(xiao_x1-2.5,xiao_x1+1.3,xiao_y-4.5,xiao_y+4.5, -65.2,-62); // USB-C zur Wandoeffnung
    color("Purple")      zbox(-25,6,2,16.5, -62,-60);                             // Step-Up (optional, Platz bis 31 x 14)
    color("#2B3038")     zbox(kf_x0, kf_x1-0.3, sw_y-sw_L/2, sw_y+sw_L/2, sw_z-sw_H/2, sw_z+sw_H/2);  // Schiebeschalter im Kaefig
    color("LightGray")   zbox(kf_x0-3, kf_x0, sw_y-0.8, sw_y+0.8, sw_z-0.8, sw_z+0.8);            // Hebel
    color("#2B2F36")     translate([12,6,-64]) rotate([0,90,0]) cylinder(d=8, h=12, $fn=24); // Elko 470 uF
}
module rahmen_dummy() {
    color("DimGray") translate([0,0,zcf]) rotate([90,0,0]) linear_extrude(frame_beam+bumper_extra-0.4, center=true)
        intersection(){
            difference(){ circle(r=tip_R,$fn=360); circle(r=tip_R-frame_depth,$fn=360); }
            polygon([[0,0],[-tip_R*1.2,tip_R*0.75],[-tip_R*1.2,tip_R*1.3],[tip_R*1.2,tip_R*1.3],[tip_R*1.2,tip_R*0.75]]);
        }
}

// Schnitt: jedes Teil einzeln schneiden, damit die Farben erhalten bleiben
module sec() { if(section) intersection(){ children(); translate([-300+lug_x1+2.6,-300,-300]) cube([300,600,600]); } else children(); }
module assembly(theta=0) {
    color("SlateGray") sec() gehaeuse();
    color("DarkSlateGray") sec() sattel();
    color("Tan") sec() deck();
    color("Tomato") sec() for(k=[0:3]) rotate([0,0,90*k]) kralle(theta);
    color("Black") sec() anschlag();
    antrieb(theta);
    servo_dummy();
    sec() elektronik_dummy();
    sec() rahmen_dummy();
    color("Ivory") sec() binder();
    color("Gold") sec() servo_halter_komplett();
    if(show_ball) color("GreenYellow", section ? 0.35 : 0.9) sec() translate([0,0,zc]) sphere(r=ball_r, $fn=64);
}

// ---------------------------------------------------------------- Kollisionspruefung (part="check")
chk = 0; chk_theta = 0;
module finger4(t) for(k=[0:3]) rotate([0,0,90*k]) kralle(t);
module horn_link(theta) {
    zsp = pivot_z + arm_len*sin(theta - swing/2);
    zl  = zsp - sp_h/2 - lug_hole;
    phi = asin(clamp((z_s - (zl - link_L))/horn_R));
    py  = y_s + horn_R*cos(phi);  pz = z_s - horn_R*sin(phi);
    hull(){
        translate([lug_x1-1.6, y_s, z_s]) rotate([0,90,0]) cylinder(d=7,h=1.6);
        translate([lug_x1-1.6, y_s+12*cos(phi), z_s-12*sin(phi)]) rotate([0,90,0]) cylinder(d=4,h=1.6);
    }
    hull(){
        translate([lug_x1, py, pz]) rotate([0,90,0]) cylinder(d=7,h=2.5);
        translate([lug_x1, 0, zl]) rotate([0,90,0]) cylinder(d=7,h=2.5);
    }
}
module spule_at(t) translate([0,0,pivot_z + arm_len*sin(t - swing/2)]) spule();
module check() {
    t = chk_theta;
    if(chk==0) intersection(){ gehaeuse(); finger4(t); }
    if(chk==1) intersection(){ gehaeuse(); spule_at(t); }
    if(chk==2) intersection(){ gehaeuse(); servo_dummy(); }
    if(chk==3) intersection(){ gehaeuse(); horn_link(t); }
    if(chk==4) intersection(){ finger4(t); spule_at(t); }
    if(chk==5) intersection(){ finger4(t); union(){ anschlag(); translate([0,0,zc]) sphere(r=ball_r-0.3,$fn=64); } }
    if(chk==6) intersection(){ gehaeuse(); union(){ sattel(); deck(); } }
    if(chk==7) intersection(){ union(){ servo_dummy(); elektronik_dummy(); } union(){ horn_link(t); spule_at(t); } }
    if(chk==8) intersection(){ gehaeuse(); elektronik_dummy(); }
    if(chk==9) intersection(){ sattel(); rahmen_dummy(); }
    if(chk==10) intersection(){ gehaeuse(); binder(); }
    if(chk==11) intersection(){ sattel(); binder(); }
    if(chk==12) intersection(){ rahmen_dummy(); binder(); }
    if(chk==13) intersection(){ servo_halter(); union(){ gehaeuse(); servo_dummy(); } }
    if(chk==14) intersection(){ servo_halter(); union(){ horn_link(t); spule_at(t); elektronik_dummy(); deck(); } }
}
if(part=="check") check();

// ---------------------------------------------------------------- Ausgabe
if(part=="assembly") rotate([180,0,0]) {
    assembly(open_deg);
}
if(part=="sattel")   translate([0,0,z_sf]) rotate([180,0,0]) sattel();   // Flachseite aufs Druckbett
if(part=="gehaeuse") rotate([180,0,0]) gehaeuse();                        // Basis aufs Druckbett
if(part=="kralle")   kralle_print();                                      // 4x drucken
if(part=="spule")    translate([0,0,sp_h/2]) rotate([180,0,0]) spule();
if(part=="anschlag") anschlag();
if(part=="deck")     translate([0,0,z_deck0]) rotate([180,0,0]) deck();   // Anschlaege nach oben
if(part=="halter")   translate([0,0,-(z_s-sv_W/2-sh_t)]) servo_halter_komplett();   // flach aufs Druckbett, Leiste oben
if(part=="v_halter") servo_halter_komplett();
// Passprobe: vier kurze Kanalstuecke 22,5 / 23 / 23,5 / 24 mm, Punkte zeigen die Nummer (1 bis 4)
probe_w = [22.5, 23, 23.5, 24];
function probe_x(i) = i == 0 ? 0 : probe_x(i-1) + probe_w[i-1] + 3;
if(part=="passprobe") difference(){
    cube([probe_x(4) + 3, 10, wall_d + 3]);
    for(i=[0:3]) {
        translate([3 + probe_x(i), -1, 3]) cube([probe_w[i], 12, wall_d + 1]);
        for(k=[0:i]) translate([3 + probe_x(i) + probe_w[i]/2 + (k - i/2)*3, 5, -0.01]) cylinder(d=1.6, h=0.8, $fn=16);
    }
}
if(part=="koppel")   koppel();
if(part=="taster")   translate([0,0,kh_top]) rotate([180,0,0]) knopfschelle_oben();   // Aussenflaeche aufs Bett: keine Bruecken
if(part=="knopf_unten") translate([0,0,kh_top]) knopfschelle_unten();                  // Aussenflaeche aufs Bett
if(part=="lochprobe") lochprobe();

// ---------------------------------------------------------------- Teile in Einbaulage fuer die 3D-Ansicht (viewer/build.py)
if(part=="v_sattel")   sattel();
if(part=="v_gehaeuse") gehaeuse();
if(part=="v_kralle")   kralle(0);
if(part=="v_spule")    spule();
if(part=="v_koppel")   translate([2.5,0,0]) rotate([0,-90,0]) koppel();
if(part=="v_anschlag") anschlag();
if(part=="v_deck")     deck();
if(part=="v_taster")   taster();
if(part=="v_servo")    servo_dummy();
if(part=="v_binder")   binder();
if(part=="v_info")     echo(FRAMETOP=frame_top_z);
if(part=="v_horn")     hull(){ rotate([0,90,0]) cylinder(d=7,h=1.6); translate([0,12,0]) rotate([0,90,0]) cylinder(d=4,h=1.6); }
