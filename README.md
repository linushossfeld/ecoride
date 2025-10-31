# EcoRide Maps 
**Intelligente E-Bike Navigation mit energieoptimierten Routen**

### Projektübersicht
EcoRide Maps ist eine iOS-App, die speziell für E-Bikes entwickelt wurde.  
Ziel ist es, Routen nicht nur nach Distanz oder Zeit, sondern auch nach **Energieeffizienz und Fahrkomfort** zu berechnen.  
Die App zeigt dem Nutzer bis zu vier alternative Wege:
1. **Akkusparend** – optimiert auf minimalen Energieverbrauch  
2. **Schnell** – optimiert auf minimale Fahrzeit  
3. **Kurz** – optimiert auf geringste Distanz  
4. **Angenehm** – vermeidet starke Steigungen und Offroad-Passagen  

EcoRide Maps funktioniert weitgehend **offline** und speichert Daten DSGVO-konform lokal oder optional über iCloud.

---

### Wissenschaftlicher Hintergrund
Diese Bachelorarbeit untersucht:
> *Wie genau lassen sich energieoptimierte Routen für E-Bikes vorhersagen?*

Dazu werden klassische Routing-Algorithmen wie **Dijkstra** und **A\*** mit einem neu entwickelten, **energie-bewussten A\***-Verfahren verglichen.  
Das Verfahren berücksichtigt:
- Höhenprofil und Steigung  
- Wegbeschaffenheit  
- Gewicht und Leistungsdaten des E-Bikes  
- Motorunterstützung und Akkuverschleiß  

Der Fokus liegt auf einem **Energieverbrauchsmodell**, das physikalische Grundlagen (Roll-, Steigungs- und Luftwiderstand) in die Routenplanung integriert.

---

### Technische Umsetzung
- **Programmiersprache:** Swift (SwiftUI + Combine)  
- **Karten:** MapLibre (Offline-Vector-Tiles, OSM-Daten)  
- **Routing:** Eigenes A*-basiertes System auf lokalem Graph  
- **Höhendaten:** SRTM / EU-DEM  
- **Datenhaltung:** Core Data + CloudKit (optional)  
- **E-Bike-Datenbank:** Lokale JSON/SQLite-Struktur mit Modell-Infos  
- **Energie-Modell:** Berechnung über physikalische Kräfte (Roll-, Luft-, Steigungswiderstand)

---

### Hauptfunktionen
- Auswahl gängiger E-Bike-Modelle (Datenbank)  
- Automatische Berechnung der Energieeffizienz pro Route  
- Akkukalibrierung durch Nutzer (Ausgleich für Verschleiß)  
- Offline-Nutzung aller Kernfunktionen  
- DSGVO-konforme Speicherung ohne Drittanbieter  

---

### Wissenschaftlicher Teil (Bachelorarbeit)
Der schriftliche Teil umfasst:
- **Ein Logbuch** der Entwicklungsschritte  
- **Eine mathematische Analyse** des Energieverbrauchsmodells  
- **Eine algorithmische Evaluation** (A* vs. energie-bewusster A*)  
- **Eine Diskussion der Ergebnisse** und möglicher Erweiterungen  

---

### Geplanter Ablauf (Kurzfassung)
1. UI & Kartenintegration  
2. Basisrouting (A*, Dijkstra)  
3. Energieverbrauchsmodell  
4. Multi-Kriterien-Routen (Akkusparend / Schnell / Kurz / Angenehm)  
5. Kalibrierung & Akkuverschleiß-Modell  
6. Evaluation & Dokumentation  

---

### Lizenz & Datenschutz
- Das Projekt dient ausschließlich **wissenschaftlichen Zwecken** im Rahmen einer Bachelorarbeit.  
- Alle Daten werden **offline oder via iCloud** gespeichert – keine Übertragung an Dritte.  
- Kartendaten: © OpenStreetMap contributors, Lizenz ODbL.

---

### Autor
**Linus Hoßfeld**  
Bachelorarbeit im Studiengang **Informatik**  
Universität Bremen
Betreuer: Prof. Dr. Sebastian Maneth
📅 Zeitraum: tbh
