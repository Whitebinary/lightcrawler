import SwiftUI
import SwiftData

struct UStVAView: View {
    @Query private var einnahmen: [Einnahme]
    @Query private var ausgaben: [Ausgabe]

    @State private var selectedYear: Int = Calendar.current.component(.year, from: Date())
    @State private var selectedQuartal: Int = currentQuartal()

    private var availableYears: [Int] {
        let allDates = einnahmen.map { $0.datum } + ausgaben.map { $0.datum }
        let years = Set(allDates.map { Calendar.current.component(.year, from: $0) })
        return Array(years).sorted(by: >)
    }

    private static func currentQuartal() -> Int {
        let month = Calendar.current.component(.month, from: Date())
        return ((month - 1) / 3) + 1
    }

    private func isInSelectedQuartal(_ date: Date) -> Bool {
        let year = Calendar.current.component(.year, from: date)
        let month = Calendar.current.component(.month, from: date)
        let quartal = ((month - 1) / 3) + 1

        return year == selectedYear && quartal == selectedQuartal
    }

    private func quartalMonths(_ quartal: Int) -> String {
        switch quartal {
        case 1: return "Januar - März"
        case 2: return "April - Juni"
        case 3: return "Juli - September"
        case 4: return "Oktober - Dezember"
        default: return ""
        }
    }

    // Umsatzsteuer aus Einnahmen (erhaltene USt)
    private var umsatzsteuerAusEinnahmen: [(steuersatz: Double, betrag: Double)] {
        let filtered = einnahmen.filter { isInSelectedQuartal($0.datum) }
        let grouped = Dictionary(grouping: filtered) { $0.steuer }
        return grouped.map { (steuersatz: $0.key, betrag: $0.value.reduce(0) { $0 + $1.steuerbetrag }) }
            .sorted { $0.steuersatz > $1.steuersatz }
    }

    // Vorsteuer aus Ausgaben (gezahlte USt, die abgezogen werden kann)
    private var vorsteuerAusAusgaben: [(steuersatz: Double, betrag: Double)] {
        let filtered = ausgaben.filter { isInSelectedQuartal($0.datum) && !$0.innergemeinschaftlicherErwerb }
        let grouped = Dictionary(grouping: filtered) { $0.steuersatz }
        return grouped.map { (steuersatz: $0.key, betrag: $0.value.reduce(0) { $0 + $1.steuerbetrag }) }
            .sorted { $0.steuersatz > $1.steuersatz }
    }

    // Innergemeinschaftlicher Erwerb (muss USt gezahlt werden)
    private var innergemeinschaftlicherErwerb: [(steuersatz: Double, netto: Double, steuer: Double)] {
        let filtered = ausgaben.filter { isInSelectedQuartal($0.datum) && $0.innergemeinschaftlicherErwerb }
        let grouped = Dictionary(grouping: filtered) { $0.steuersatz }
        return grouped.map { (
            steuersatz: $0.key,
            netto: $0.value.reduce(0) { $0 + $1.nettobetrag },
            steuer: $0.value.reduce(0) { $0 + $1.steuerbetrag }
        ) }.sorted { $0.steuersatz > $1.steuersatz }
    }

    private var gesamtUmsatzsteuer: Double {
        umsatzsteuerAusEinnahmen.reduce(0) { $0 + $1.betrag }
    }

    private var gesamtVorsteuer: Double {
        vorsteuerAusAusgaben.reduce(0) { $0 + $1.betrag }
    }

    private var gesamtIGErwerbSteuer: Double {
        innergemeinschaftlicherErwerb.reduce(0) { $0 + $1.steuer }
    }

    // Bei IG-Erwerb: Umsatzsteuer zahlen, aber auch als Vorsteuer abziehen
    // Netto: USt aus Einnahmen - Vorsteuer aus normalen Ausgaben
    private var zahllast: Double {
        gesamtUmsatzsteuer - gesamtVorsteuer
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header mit Quartal/Jahresauswahl
                HStack {
                    Text("Umsatzsteuer-Voranmeldung")
                        .font(.title)
                        .fontWeight(.bold)

                    Spacer()

                    Picker("Jahr", selection: $selectedYear) {
                        ForEach(availableYears.isEmpty ? [Calendar.current.component(.year, from: Date())] : availableYears, id: \.self) { year in
                            Text("\(year)").tag(year)
                        }
                    }
                    .frame(width: 100)

                    Picker("Quartal", selection: $selectedQuartal) {
                        ForEach(1...4, id: \.self) { quartal in
                            Text("Q\(quartal)").tag(quartal)
                        }
                    }
                    .frame(width: 80)
                }
                .padding()

                Text(quartalMonths(selectedQuartal))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)

                // Zusammenfassung
                GroupBox {
                    VStack(spacing: 16) {
                        HStack {
                            Text("Umsatzsteuer (aus Einnahmen)")
                                .fontWeight(.semibold)
                            Spacer()
                            Text(gesamtUmsatzsteuer.formatted(.currency(code: "EUR")))
                                .foregroundColor(.red)
                                .fontWeight(.bold)
                        }

                        Divider()

                        HStack {
                            Text("Vorsteuer (aus Ausgaben)")
                                .fontWeight(.semibold)
                            Spacer()
                            Text(gesamtVorsteuer.formatted(.currency(code: "EUR")))
                                .foregroundColor(.green)
                                .fontWeight(.bold)
                        }

                        if gesamtIGErwerbSteuer > 0 {
                            Divider()

                            HStack {
                                Text("Innergemeinschaftlicher Erwerb (USt)")
                                    .fontWeight(.semibold)
                                Spacer()
                                Text(gesamtIGErwerbSteuer.formatted(.currency(code: "EUR")))
                                    .foregroundColor(.purple)
                                    .fontWeight(.bold)
                            }

                            Text("(wird als Vorsteuer wieder abgezogen)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        Divider()

                        HStack {
                            Text("Zahllast / Erstattung")
                                .font(.title3)
                                .fontWeight(.bold)
                            Spacer()
                            Text(zahllast.formatted(.currency(code: "EUR")))
                                .font(.title3)
                                .foregroundColor(zahllast > 0 ? .red : .green)
                                .fontWeight(.bold)
                        }

                        if zahllast > 0 {
                            Text("Zu zahlen an das Finanzamt")
                                .font(.caption)
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        } else if zahllast < 0 {
                            Text("Erstattung vom Finanzamt")
                                .font(.caption)
                                .foregroundColor(.green)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding()
                }
                .padding(.horizontal)

                // Umsatzsteuer Details
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Umsatzsteuer nach Steuersätzen")
                            .font(.headline)
                            .padding(.bottom, 4)

                        if umsatzsteuerAusEinnahmen.isEmpty {
                            Text("Keine Umsatzsteuer für dieses Quartal")
                                .foregroundColor(.secondary)
                                .padding(.vertical, 8)
                        } else {
                            ForEach(umsatzsteuerAusEinnahmen, id: \.steuersatz) { item in
                                HStack {
                                    Text("\(item.steuersatz.formatted(.number.precision(.fractionLength(0))))% Umsatzsteuer")
                                    Spacer()
                                    Text(item.betrag.formatted(.currency(code: "EUR")))
                                        .foregroundColor(.red)
                                }
                            }

                            Divider()

                            HStack {
                                Text("Summe Umsatzsteuer")
                                    .fontWeight(.semibold)
                                Spacer()
                                Text(gesamtUmsatzsteuer.formatted(.currency(code: "EUR")))
                                    .foregroundColor(.red)
                                    .fontWeight(.bold)
                            }
                        }
                    }
                    .padding()
                }
                .padding(.horizontal)

                // Vorsteuer Details
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Vorsteuer nach Steuersätzen")
                            .font(.headline)
                            .padding(.bottom, 4)

                        if vorsteuerAusAusgaben.isEmpty {
                            Text("Keine Vorsteuer für dieses Quartal")
                                .foregroundColor(.secondary)
                                .padding(.vertical, 8)
                        } else {
                            ForEach(vorsteuerAusAusgaben, id: \.steuersatz) { item in
                                HStack {
                                    Text("\(item.steuersatz.formatted(.number.precision(.fractionLength(0))))% Vorsteuer")
                                    Spacer()
                                    Text(item.betrag.formatted(.currency(code: "EUR")))
                                        .foregroundColor(.green)
                                }
                            }

                            Divider()

                            HStack {
                                Text("Summe Vorsteuer")
                                    .fontWeight(.semibold)
                                Spacer()
                                Text(gesamtVorsteuer.formatted(.currency(code: "EUR")))
                                    .foregroundColor(.green)
                                    .fontWeight(.bold)
                            }
                        }
                    }
                    .padding()
                }
                .padding(.horizontal)

                // Innergemeinschaftlicher Erwerb
                if !innergemeinschaftlicherErwerb.isEmpty {
                    GroupBox {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Innergemeinschaftlicher Erwerb")
                                .font(.headline)
                                .padding(.bottom, 4)

                            Text("Bei innergemeinschaftlichem Erwerb muss Umsatzsteuer gezahlt werden, diese kann aber als Vorsteuer wieder abgezogen werden.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.bottom, 8)

                            ForEach(innergemeinschaftlicherErwerb, id: \.steuersatz) { item in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text("\(item.steuersatz.formatted(.number.precision(.fractionLength(0))))% IG-Erwerb")
                                            .fontWeight(.medium)
                                        Spacer()
                                    }

                                    HStack {
                                        Text("Nettobetrag")
                                            .font(.caption)
                                        Spacer()
                                        Text(item.netto.formatted(.currency(code: "EUR")))
                                            .font(.caption)
                                    }

                                    HStack {
                                        Text("Umsatzsteuer zu zahlen")
                                            .font(.caption)
                                        Spacer()
                                        Text(item.steuer.formatted(.currency(code: "EUR")))
                                            .font(.caption)
                                            .foregroundColor(.purple)
                                    }

                                    HStack {
                                        Text("Vorsteuerabzug")
                                            .font(.caption)
                                        Spacer()
                                        Text(item.steuer.formatted(.currency(code: "EUR")))
                                            .font(.caption)
                                            .foregroundColor(.green)
                                    }

                                    Divider()
                                }
                            }

                            HStack {
                                Text("Netto-Effekt auf Zahllast")
                                    .fontWeight(.semibold)
                                Spacer()
                                Text("0,00 €")
                                    .foregroundColor(.secondary)
                                    .fontWeight(.semibold)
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
    UStVAView()
        .modelContainer(for: [
            Einnahme.self,
            Ausgabe.self
        ])
}
