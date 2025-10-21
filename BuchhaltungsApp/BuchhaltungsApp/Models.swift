import Foundation
import SwiftData

// MARK: - Enums

enum EinnahmeStatus: String, Codable, CaseIterable {
    case bezahlt = "Bezahlt"
    case rechnungErstellt = "Rechnung erstellt"
}

enum EinnahmeKategorie: String, Codable, CaseIterable {
    case warenverkauf = "Warenverkauf"
    case dienstleistung = "Dienstleistung"
    case vermietung = "Vermietung"
    case sonstiges = "Sonstiges"
}

enum VermietungStatus: String, Codable, CaseIterable {
    case laufend = "Laufend"
    case beendet = "Beendet"
    case bezahlt = "Bezahlt"
}

enum AusgabenKategorie: String, Codable, CaseIterable {
    case waren = "Waren"
    case miete = "Miete"
    case versicherung = "Versicherung"
    case marketing = "Marketing"
    case büromaterial = "Büromaterial"
    case reisekosten = "Reisekosten"
    case telekommunikation = "Telekommunikation"
    case sonstiges = "Sonstiges"
}

// MARK: - Models

@Model
final class Einnahme {
    var id: UUID
    var datum: Date
    var beschreibung: String
    var betrag: Double
    var steuer: Double
    var kategorie: String
    var status: String

    init(datum: Date, beschreibung: String, betrag: Double, steuer: Double, kategorie: EinnahmeKategorie, status: EinnahmeStatus) {
        self.id = UUID()
        self.datum = datum
        self.beschreibung = beschreibung
        self.betrag = betrag
        self.steuer = steuer
        self.kategorie = kategorie.rawValue
        self.status = status.rawValue
    }

    var einnahmeKategorie: EinnahmeKategorie {
        EinnahmeKategorie(rawValue: kategorie) ?? .sonstiges
    }

    var einnahmeStatus: EinnahmeStatus {
        EinnahmeStatus(rawValue: status) ?? .rechnungErstellt
    }

    var nettobetrag: Double {
        betrag / (1 + steuer / 100)
    }

    var steuerbetrag: Double {
        betrag - nettobetrag
    }
}

@Model
final class Ausgabe {
    var id: UUID
    var datum: Date
    var betrag: Double
    var kategorie: String
    var beschreibung: String
    var steuersatz: Double
    var innergemeinschaftlicherErwerb: Bool

    init(datum: Date, betrag: Double, kategorie: AusgabenKategorie, beschreibung: String, steuersatz: Double, innergemeinschaftlicherErwerb: Bool) {
        self.id = UUID()
        self.datum = datum
        self.betrag = betrag
        self.kategorie = kategorie.rawValue
        self.beschreibung = beschreibung
        self.steuersatz = steuersatz
        self.innergemeinschaftlicherErwerb = innergemeinschaftlicherErwerb
    }

    var ausgabenKategorie: AusgabenKategorie {
        AusgabenKategorie(rawValue: kategorie) ?? .sonstiges
    }

    var nettobetrag: Double {
        betrag / (1 + steuersatz / 100)
    }

    var steuerbetrag: Double {
        betrag - nettobetrag
    }
}

@Model
final class Vermietung {
    var id: UUID
    var startzeit: Date
    var name: String
    var equipment: String
    var dauerInMonaten: Int
    var betrag: Double
    var status: String

    init(startzeit: Date, name: String, equipment: String, dauerInMonaten: Int, betrag: Double, status: VermietungStatus) {
        self.id = UUID()
        self.startzeit = startzeit
        self.name = name
        self.equipment = equipment
        self.dauerInMonaten = dauerInMonaten
        self.betrag = betrag
        self.status = status.rawValue
    }

    var vermietungStatus: VermietungStatus {
        VermietungStatus(rawValue: status) ?? .laufend
    }

    var endzeitpunkt: Date {
        Calendar.current.date(byAdding: .month, value: dauerInMonaten, to: startzeit) ?? startzeit
    }
}

@Model
final class InventarArtikel {
    var id: UUID
    var artikel: String
    var kategorie: String
    var preisProStueck: Double
    var stueckzahl: Int

    init(artikel: String, kategorie: String, preisProStueck: Double, stueckzahl: Int) {
        self.id = UUID()
        self.artikel = artikel
        self.kategorie = kategorie
        self.preisProStueck = preisProStueck
        self.stueckzahl = stueckzahl
    }

    var gesamtpreis: Double {
        Double(stueckzahl) * preisProStueck
    }
}

@Model
final class Privatentnahme {
    var id: UUID
    var datum: Date
    var betrag: Double
    var beschreibung: String

    init(datum: Date, betrag: Double, beschreibung: String) {
        self.id = UUID()
        self.datum = datum
        self.betrag = betrag
        self.beschreibung = beschreibung
    }
}

@Model
final class Privateinlage {
    var id: UUID
    var datum: Date
    var betrag: Double
    var beschreibung: String
    var automatischErstellt: Bool

    init(datum: Date, betrag: Double, beschreibung: String, automatischErstellt: Bool = false) {
        self.id = UUID()
        self.datum = datum
        self.betrag = betrag
        self.beschreibung = beschreibung
        self.automatischErstellt = automatischErstellt
    }
}
