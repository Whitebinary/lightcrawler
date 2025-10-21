# Buchhaltungs-App für macOS

Eine umfassende macOS-Anwendung zur Buchhaltung für Kleingewerbe, entwickelt mit SwiftUI und SwiftData.

## Funktionen

### Dashboard
- Übersicht über Gesamteinnahmen und -ausgaben
- Umsatz (ohne Privateinlagen) und Ausgaben (ohne Privatentnahmen)
- Anzeige von Privatentnahmen und -einlagen
- Übersicht über offene Posten
- Gewinn/Verlust-Anzeige

### Einnahmen
- Erfassung von Einnahmen mit:
  - Datum
  - Beschreibung
  - Betrag (Brutto)
  - Steuersatz (0%, 7%, 19%)
  - Kategorie (Warenverkauf, Dienstleistung, Vermietung, Sonstiges)
  - Status (Bezahlt, Rechnung erstellt)
- Automatische Berechnung von Netto- und Steuerbetrag
- Bearbeitung und Löschung von Einträgen

### Ausgaben
- Erfassung von Ausgaben mit:
  - Datum
  - Betrag (Brutto)
  - Kategorie (Waren, Miete, Versicherung, Marketing, etc.)
  - Beschreibung
  - Steuersatz (0%, 7%, 19%)
  - Kennzeichnung als innergemeinschaftlicher Erwerb
- Automatische Berechnung von Netto- und Steuerbetrag
- Bearbeitung und Löschung von Einträgen

### Vermietung
- Verwaltung von Vermietungen mit:
  - Startdatum
  - Name des Mieters
  - Equipment (Notizfeld)
  - Dauer in Monaten
  - Automatische Berechnung des Enddatums
  - Betrag
  - Status (Laufend, Beendet, Bezahlt)
- Bearbeitung und Löschung von Einträgen

### Inventar
- Verwaltung von Inventarartikeln mit:
  - Artikelname
  - Kategorie
  - Preis pro Stück
  - Stückzahl
  - Automatische Berechnung des Gesamtpreises
- Übersicht über Gesamtwert und Gesamtstückzahl
- Bearbeitung und Löschung von Einträgen

### Privatbereich
- **Privatentnahmen:**
  - Erfassung mit Datum, Betrag und Beschreibung
  - Automatische Erstellung einer Privateinlage beim Speichern
  - Keine Verrechnung im geschäftlichen Umsatz

- **Privateinlagen:**
  - Manuelle Erfassung möglich
  - Kennzeichnung von automatisch erstellten Einlagen
  - Automatisch erstellte Einlagen können nicht gelöscht werden

### Kassenbuch
- Chronologische Auflistung aller Transaktionen
- Filterung nach Jahr und Monat
- Anzeige von:
  - Einnahmen
  - Ausgaben
  - Privatentnahmen
  - Privateinlagen
- Übersicht über Gesamteinnahmen, Gesamtausgaben und Saldo

### EÜR (Einnahme-Überschuss-Rechnung)
- Automatische Berechnung der EÜR
- Jahresweise Auswahl
- Aufschlüsselung nach Kategorien:
  - Einnahmen nach Kategorien
  - Ausgaben nach Kategorien
- Anzeige von:
  - Gesamteinnahmen
  - Gesamtausgaben
  - Gewinn/Verlust
  - Privatbereich (nicht steuerrelevant)

### UStVA (Umsatzsteuer-Voranmeldung)
- Quartalsweise Berechnung
- Automatische Berechnung von:
  - Umsatzsteuer aus Einnahmen
  - Vorsteuer aus Ausgaben
  - Innergemeinschaftlicher Erwerb (USt muss gezahlt, aber als Vorsteuer abgezogen werden)
- Aufschlüsselung nach Steuersätzen
- Berechnung der Zahllast oder Erstattung

## Technische Details

### Anforderungen
- macOS 14.0 oder höher
- Xcode 15.0 oder höher
- Swift 5.0

### Verwendete Technologien
- **SwiftUI:** Moderne UI-Framework für macOS
- **SwiftData:** Persistenz-Framework für Datenmodelle
- **AppKit:** macOS-spezifische Komponenten

### Datenmodelle
- `Einnahme`: Geschäftseinnahmen
- `Ausgabe`: Geschäftsausgaben
- `Vermietung`: Vermietungsverträge
- `InventarArtikel`: Inventarartikel
- `Privatentnahme`: Private Entnahmen
- `Privateinlage`: Private Einlagen

## Installation und Nutzung

1. Öffnen Sie `BuchhaltungsApp.xcodeproj` in Xcode
2. Wählen Sie "My Mac" als Ziel
3. Klicken Sie auf den "Run"-Button oder drücken Sie Cmd+R
4. Die App wird kompiliert und gestartet

## Datenspeicherung

Alle Daten werden automatisch mit SwiftData gespeichert. Die Daten bleiben zwischen App-Neustarts erhalten und werden lokal auf Ihrem Mac gespeichert.

## Hinweise

- Alle Beträge werden in Euro (EUR) angezeigt
- Die App verwendet das deutsche Währungsformat
- Privatentnahmen werden automatisch durch Privateinlagen ausgeglichen, um eine korrekte Buchhaltung zu gewährleisten
- Bei innergemeinschaftlichem Erwerb wird die Umsatzsteuer zwar berechnet und in der UStVA angezeigt, hat aber keinen Einfluss auf die Zahllast, da sie als Vorsteuer abgezogen wird

## Entwickler-Informationen

Diese App wurde mit SwiftUI und SwiftData für macOS entwickelt. Sie nutzt moderne Apple-Frameworks und folgt den Best Practices für macOS-Entwicklung.

### Projektstruktur
```
BuchhaltungsApp/
├── BuchhaltungsApp/
│   ├── BuchhaltungsApp.swift          # App-Entry-Point
│   ├── ContentView.swift              # Haupt-Navigation
│   ├── Models.swift                   # Datenmodelle
│   ├── DashboardView.swift            # Dashboard
│   ├── EinnahmenView.swift            # Einnahmen-Verwaltung
│   ├── AusgabenView.swift             # Ausgaben-Verwaltung
│   ├── VermietungView.swift           # Vermietungs-Verwaltung
│   ├── InventarView.swift             # Inventar-Verwaltung
│   ├── PrivatView.swift               # Privat-Verwaltung
│   ├── KassenbuchView.swift           # Kassenbuch
│   ├── EUERView.swift                 # EÜR
│   ├── UStVAView.swift                # UStVA
│   └── BuchhaltungsApp.entitlements   # App-Berechtigungen
└── BuchhaltungsApp.xcodeproj/         # Xcode-Projekt
```

## Lizenz

Diese App wurde für den persönlichen Gebrauch entwickelt.

## Support

Bei Fragen oder Problemen wenden Sie sich bitte an den Entwickler.
