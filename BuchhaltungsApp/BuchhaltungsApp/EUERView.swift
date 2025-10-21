import SwiftUI
import SwiftData

struct EUERView: View {
    @Query private var einnahmen: [Einnahme]
    @Query private var ausgaben: [Ausgabe]
    @Query private var privatentnahmen: [Privatentnahme]
    @Query private var privateinlagen: [Privateinlage]

    @State private var selectedYear: Int = Calendar.current.component(.year, from: Date())

    private var availableYears: [Int] {
        let allDates = einnahmen.map { $0.datum } + ausgaben.map { $0.datum }
        let years = Set(allDates.map { Calendar.current.component(.year, from: $0) })
        return Array(years).sorted(by: >)
    }

    private func isInSelectedYear(_ date: Date) -> Bool {
        Calendar.current.component(.year, from: date) == selectedYear
    }

    // Einnahmen nach Kategorien
    private var einnahmenNachKategorie: [(kategorie: String, betrag: Double)] {
        let filtered = einnahmen.filter { isInSelectedYear($0.datum) }
        let grouped = Dictionary(grouping: filtered) { $0.einnahmeKategorie.rawValue }
        return grouped.map { (kategorie: $0.key, betrag: $0.value.reduce(0) { $0 + $1.betrag }) }
            .sorted { $0.kategorie < $1.kategorie }
    }

    // Ausgaben nach Kategorien
    private var ausgabenNachKategorie: [(kategorie: String, betrag: Double)] {
        let filtered = ausgaben.filter { isInSelectedYear($0.datum) }
        let grouped = Dictionary(grouping: filtered) { $0.ausgabenKategorie.rawValue }
        return grouped.map { (kategorie: $0.key, betrag: $0.value.reduce(0) { $0 + $1.betrag }) }
            .sorted { $0.kategorie < $1.kategorie }
    }

    private var gesamtEinnahmen: Double {
        einnahmen.filter { isInSelectedYear($0.datum) }.reduce(0) { $0 + $1.betrag }
    }

    private var gesamtAusgaben: Double {
        ausgaben.filter { isInSelectedYear($0.datum) }.reduce(0) { $0 + $1.betrag }
    }

    private var gesamtPrivatentnahmen: Double {
        privatentnahmen.filter { isInSelectedYear($0.datum) }.reduce(0) { $0 + $1.betrag }
    }

    private var gesamtPrivateinlagen: Double {
        privateinlagen.filter { isInSelectedYear($0.datum) }.reduce(0) { $0 + $1.betrag }
    }

    private var gewinn: Double {
        gesamtEinnahmen - gesamtAusgaben
    }

    private var gewinnOhnePrivat: Double {
        // Einnahmen ohne Privateinlagen - Ausgaben ohne Privatentnahmen
        let einnahmenOhnePrivat = gesamtEinnahmen
        let ausgabenOhnePrivat = gesamtAusgaben
        return einnahmenOhnePrivat - ausgabenOhnePrivat
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header mit Jahresauswahl
                HStack {
                    Text("Einnahme-Überschuss-Rechnung")
                        .font(.title)
                        .fontWeight(.bold)

                    Spacer()

                    Picker("Jahr", selection: $selectedYear) {
                        ForEach(availableYears.isEmpty ? [Calendar.current.component(.year, from: Date())] : availableYears, id: \.self) { year in
                            Text("\(year)").tag(year)
                        }
                    }
                    .frame(width: 100)
                }
                .padding()

                // Zusammenfassung
                GroupBox {
                    VStack(spacing: 16) {
                        HStack {
                            Text("Gesamteinnahmen")
                                .fontWeight(.semibold)
                            Spacer()
                            Text(gesamtEinnahmen.formatted(.currency(code: "EUR")))
                                .foregroundColor(.green)
                                .fontWeight(.bold)
                        }

                        Divider()

                        HStack {
                            Text("Gesamtausgaben")
                                .fontWeight(.semibold)
                            Spacer()
                            Text(gesamtAusgaben.formatted(.currency(code: "EUR")))
                                .foregroundColor(.red)
                                .fontWeight(.bold)
                        }

                        Divider()

                        HStack {
                            Text("Gewinn/Verlust")
                                .font(.title3)
                                .fontWeight(.bold)
                            Spacer()
                            Text(gewinn.formatted(.currency(code: "EUR")))
                                .font(.title3)
                                .foregroundColor(gewinn >= 0 ? .green : .red)
                                .fontWeight(.bold)
                        }
                    }
                    .padding()
                }
                .padding(.horizontal)

                // Einnahmen Details
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Einnahmen nach Kategorien")
                            .font(.headline)
                            .padding(.bottom, 4)

                        if einnahmenNachKategorie.isEmpty {
                            Text("Keine Einnahmen für dieses Jahr")
                                .foregroundColor(.secondary)
                                .padding(.vertical, 8)
                        } else {
                            ForEach(einnahmenNachKategorie, id: \.kategorie) { item in
                                HStack {
                                    Text(item.kategorie)
                                    Spacer()
                                    Text(item.betrag.formatted(.currency(code: "EUR")))
                                        .foregroundColor(.green)
                                }
                            }

                            Divider()

                            HStack {
                                Text("Summe Einnahmen")
                                    .fontWeight(.semibold)
                                Spacer()
                                Text(gesamtEinnahmen.formatted(.currency(code: "EUR")))
                                    .foregroundColor(.green)
                                    .fontWeight(.bold)
                            }
                        }
                    }
                    .padding()
                }
                .padding(.horizontal)

                // Ausgaben Details
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ausgaben nach Kategorien")
                            .font(.headline)
                            .padding(.bottom, 4)

                        if ausgabenNachKategorie.isEmpty {
                            Text("Keine Ausgaben für dieses Jahr")
                                .foregroundColor(.secondary)
                                .padding(.vertical, 8)
                        } else {
                            ForEach(ausgabenNachKategorie, id: \.kategorie) { item in
                                HStack {
                                    Text(item.kategorie)
                                    Spacer()
                                    Text(item.betrag.formatted(.currency(code: "EUR")))
                                        .foregroundColor(.red)
                                }
                            }

                            Divider()

                            HStack {
                                Text("Summe Ausgaben")
                                    .fontWeight(.semibold)
                                Spacer()
                                Text(gesamtAusgaben.formatted(.currency(code: "EUR")))
                                    .foregroundColor(.red)
                                    .fontWeight(.bold)
                            }
                        }
                    }
                    .padding()
                }
                .padding(.horizontal)

                // Privatbereich
                if gesamtPrivatentnahmen > 0 || gesamtPrivateinlagen > 0 {
                    GroupBox {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Privatbereich (nicht steuerrelevant)")
                                .font(.headline)
                                .padding(.bottom, 4)

                            HStack {
                                Text("Privatentnahmen")
                                Spacer()
                                Text(gesamtPrivatentnahmen.formatted(.currency(code: "EUR")))
                                    .foregroundColor(.orange)
                            }

                            HStack {
                                Text("Privateinlagen")
                                Spacer()
                                Text(gesamtPrivateinlagen.formatted(.currency(code: "EUR")))
                                    .foregroundColor(.blue)
                            }
                        }
                        .padding()
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
    }
}

#Preview {
    EUERView()
        .modelContainer(for: [
            Einnahme.self,
            Ausgabe.self,
            Privatentnahme.self,
            Privateinlage.self
        ])
}
