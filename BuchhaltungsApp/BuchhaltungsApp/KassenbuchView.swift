import SwiftUI
import SwiftData

struct KassenbuchEintrag: Identifiable {
    let id = UUID()
    let datum: Date
    let beschreibung: String
    let einnahme: Double?
    let ausgabe: Double?
    let typ: String
    let kategorie: String
}

struct KassenbuchView: View {
    @Query private var einnahmen: [Einnahme]
    @Query private var ausgaben: [Ausgabe]
    @Query private var privatentnahmen: [Privatentnahme]
    @Query private var privateinlagen: [Privateinlage]

    @State private var selectedYear: Int = Calendar.current.component(.year, from: Date())
    @State private var selectedMonth: Int = Calendar.current.component(.month, from: Date())
    @State private var showAllEntries = false

    private var availableYears: [Int] {
        let allDates = einnahmen.map { $0.datum } +
                      ausgaben.map { $0.datum } +
                      privatentnahmen.map { $0.datum } +
                      privateinlagen.map { $0.datum }

        let years = Set(allDates.map { Calendar.current.component(.year, from: $0) })
        return Array(years).sorted(by: >)
    }

    private var kassenbuchEintraege: [KassenbuchEintrag] {
        var eintraege: [KassenbuchEintrag] = []

        // Einnahmen hinzufügen
        for einnahme in einnahmen {
            if showAllEntries || (Calendar.current.component(.year, from: einnahme.datum) == selectedYear &&
                                  Calendar.current.component(.month, from: einnahme.datum) == selectedMonth) {
                eintraege.append(KassenbuchEintrag(
                    datum: einnahme.datum,
                    beschreibung: einnahme.beschreibung,
                    einnahme: einnahme.betrag,
                    ausgabe: nil,
                    typ: "Einnahme",
                    kategorie: einnahme.einnahmeKategorie.rawValue
                ))
            }
        }

        // Ausgaben hinzufügen
        for ausgabe in ausgaben {
            if showAllEntries || (Calendar.current.component(.year, from: ausgabe.datum) == selectedYear &&
                                  Calendar.current.component(.month, from: ausgabe.datum) == selectedMonth) {
                eintraege.append(KassenbuchEintrag(
                    datum: ausgabe.datum,
                    beschreibung: ausgabe.beschreibung,
                    einnahme: nil,
                    ausgabe: ausgabe.betrag,
                    typ: "Ausgabe",
                    kategorie: ausgabe.ausgabenKategorie.rawValue
                ))
            }
        }

        // Privatentnahmen hinzufügen
        for entnahme in privatentnahmen {
            if showAllEntries || (Calendar.current.component(.year, from: entnahme.datum) == selectedYear &&
                                  Calendar.current.component(.month, from: entnahme.datum) == selectedMonth) {
                eintraege.append(KassenbuchEintrag(
                    datum: entnahme.datum,
                    beschreibung: entnahme.beschreibung,
                    einnahme: nil,
                    ausgabe: entnahme.betrag,
                    typ: "Privatentnahme",
                    kategorie: "Privat"
                ))
            }
        }

        // Privateinlagen hinzufügen
        for einlage in privateinlagen {
            if showAllEntries || (Calendar.current.component(.year, from: einlage.datum) == selectedYear &&
                                  Calendar.current.component(.month, from: einlage.datum) == selectedMonth) {
                eintraege.append(KassenbuchEintrag(
                    datum: einlage.datum,
                    beschreibung: einlage.beschreibung,
                    einnahme: einlage.betrag,
                    ausgabe: nil,
                    typ: "Privateinlage",
                    kategorie: "Privat"
                ))
            }
        }

        return eintraege.sorted { $0.datum > $1.datum }
    }

    private var gesamtEinnahmen: Double {
        kassenbuchEintraege.compactMap { $0.einnahme }.reduce(0, +)
    }

    private var gesamtAusgaben: Double {
        kassenbuchEintraege.compactMap { $0.ausgabe }.reduce(0, +)
    }

    private var saldo: Double {
        gesamtEinnahmen - gesamtAusgaben
    }

    var body: some View {
        VStack(spacing: 0) {
            // Filter und Statistik
            VStack(spacing: 12) {
                HStack {
                    Toggle("Alle Einträge", isOn: $showAllEntries)
                        .toggleStyle(.switch)

                    Spacer()

                    if !showAllEntries {
                        Picker("Jahr", selection: $selectedYear) {
                            ForEach(availableYears.isEmpty ? [Calendar.current.component(.year, from: Date())] : availableYears, id: \.self) { year in
                                Text("\(year)").tag(year)
                            }
                        }
                        .frame(width: 100)

                        Picker("Monat", selection: $selectedMonth) {
                            ForEach(1...12, id: \.self) { month in
                                Text(monthName(month)).tag(month)
                            }
                        }
                        .frame(width: 120)
                    }
                }

                HStack(spacing: 20) {
                    StatCard(title: "Einnahmen", value: gesamtEinnahmen, color: .green)
                    StatCard(title: "Ausgaben", value: gesamtAusgaben, color: .red)
                    StatCard(title: "Saldo", value: saldo, color: saldo >= 0 ? .green : .red)
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // Kassenbuch-Tabelle
            if kassenbuchEintraege.isEmpty {
                VStack {
                    Spacer()
                    Text("Keine Einträge für diesen Zeitraum")
                        .foregroundColor(.secondary)
                    Spacer()
                }
            } else {
                Table(kassenbuchEintraege) {
                    TableColumn("Datum") { eintrag in
                        Text(eintrag.datum.formatted(date: .abbreviated, time: .omitted))
                    }
                    .width(min: 100, ideal: 120)

                    TableColumn("Typ") { eintrag in
                        Text(eintrag.typ)
                            .fontWeight(.medium)
                    }
                    .width(min: 100, ideal: 130)

                    TableColumn("Kategorie") { eintrag in
                        Text(eintrag.kategorie)
                    }
                    .width(min: 100, ideal: 150)

                    TableColumn("Beschreibung") { eintrag in
                        Text(eintrag.beschreibung)
                    }
                    .width(min: 150, ideal: 250)

                    TableColumn("Einnahme") { eintrag in
                        if let einnahme = eintrag.einnahme {
                            Text(einnahme.formatted(.currency(code: "EUR")))
                                .foregroundColor(.green)
                                .fontWeight(.semibold)
                        } else {
                            Text("-")
                                .foregroundColor(.secondary)
                        }
                    }
                    .width(min: 100, ideal: 120)

                    TableColumn("Ausgabe") { eintrag in
                        if let ausgabe = eintrag.ausgabe {
                            Text(ausgabe.formatted(.currency(code: "EUR")))
                                .foregroundColor(.red)
                                .fontWeight(.semibold)
                        } else {
                            Text("-")
                                .foregroundColor(.secondary)
                        }
                    }
                    .width(min: 100, ideal: 120)

                    TableColumn("Saldo") { eintrag in
                        let betrag = (eintrag.einnahme ?? 0) - (eintrag.ausgabe ?? 0)
                        Text(betrag.formatted(.currency(code: "EUR")))
                            .foregroundColor(betrag >= 0 ? .green : .red)
                    }
                    .width(min: 100, ideal: 120)
                }
            }
        }
    }

    private func monthName(_ month: Int) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "de_DE")
        return formatter.monthSymbols[month - 1]
    }
}

#Preview {
    KassenbuchView()
        .modelContainer(for: [
            Einnahme.self,
            Ausgabe.self,
            Privatentnahme.self,
            Privateinlage.self
        ])
}
