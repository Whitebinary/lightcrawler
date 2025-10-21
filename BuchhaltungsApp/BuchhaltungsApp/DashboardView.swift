import SwiftUI
import SwiftData

struct DashboardView: View {
    @Query private var einnahmen: [Einnahme]
    @Query private var ausgaben: [Ausgabe]
    @Query private var vermietungen: [Vermietung]
    @Query private var privatentnahmen: [Privatentnahme]
    @Query private var privateinlagen: [Privateinlage]

    private var gesamteinnahme: Double {
        einnahmen.reduce(0) { $0 + $1.betrag }
    }

    private var gesamtausgabe: Double {
        ausgaben.reduce(0) { $0 + $1.betrag }
    }

    private var umsatzOhnePrivateinlagen: Double {
        let einnahmenGesamt = einnahmen.reduce(0) { $0 + $1.betrag }
        return einnahmenGesamt
    }

    private var ausgabenOhnePrivatentnahmen: Double {
        ausgaben.reduce(0) { $0 + $1.betrag }
    }

    private var gesamtPrivatentnahmen: Double {
        privatentnahmen.reduce(0) { $0 + $1.betrag }
    }

    private var gesamtPrivateinlagen: Double {
        privateinlagen.reduce(0) { $0 + $1.betrag }
    }

    private var offenePosten: [Any] {
        var posten: [Any] = []

        // Offene Einnahmen (Status: Rechnung erstellt)
        let offeneEinnahmen = einnahmen.filter { $0.einnahmeStatus == .rechnungErstellt }
        posten.append(contentsOf: offeneEinnahmen)

        // Laufende Vermietungen
        let laufendeVermietungen = vermietungen.filter { $0.vermietungStatus == .laufend }
        posten.append(contentsOf: laufendeVermietungen)

        return posten
    }

    private var offenePostenBetrag: Double {
        var betrag = 0.0

        let offeneEinnahmen = einnahmen.filter { $0.einnahmeStatus == .rechnungErstellt }
        betrag += offeneEinnahmen.reduce(0) { $0 + $1.betrag }

        let laufendeVermietungen = vermietungen.filter { $0.vermietungStatus == .laufend }
        betrag += laufendeVermietungen.reduce(0) { $0 + $1.betrag }

        return betrag
    }

    private var gewinn: Double {
        umsatzOhnePrivateinlagen - ausgabenOhnePrivatentnahmen
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Hauptkennzahlen
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                    DashboardCard(
                        title: "Gesamteinnahme",
                        value: gesamteinnahme,
                        color: .green,
                        icon: "arrow.down.circle.fill"
                    )

                    DashboardCard(
                        title: "Gesamtausgabe",
                        value: gesamtausgabe,
                        color: .red,
                        icon: "arrow.up.circle.fill"
                    )

                    DashboardCard(
                        title: "Umsatz (ohne Privateinlagen)",
                        value: umsatzOhnePrivateinlagen,
                        color: .blue,
                        icon: "chart.line.uptrend.xyaxis"
                    )

                    DashboardCard(
                        title: "Ausgaben (ohne Privatentnahmen)",
                        value: ausgabenOhnePrivatentnahmen,
                        color: .orange,
                        icon: "chart.line.downtrend.xyaxis"
                    )

                    DashboardCard(
                        title: "Gewinn/Verlust",
                        value: gewinn,
                        color: gewinn >= 0 ? .green : .red,
                        icon: gewinn >= 0 ? "arrow.up.right.circle.fill" : "arrow.down.right.circle.fill"
                    )

                    DashboardCard(
                        title: "Offene Posten",
                        value: offenePostenBetrag,
                        color: .purple,
                        icon: "clock.fill"
                    )
                }

                // Privatbereich
                VStack(alignment: .leading, spacing: 10) {
                    Text("Privatbereich")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)

                    HStack(spacing: 20) {
                        DashboardCard(
                            title: "Privatentnahmen",
                            value: gesamtPrivatentnahmen,
                            color: .pink,
                            icon: "person.crop.circle.badge.minus"
                        )

                        DashboardCard(
                            title: "Privateinlagen",
                            value: gesamtPrivateinlagen,
                            color: .teal,
                            icon: "person.crop.circle.badge.plus"
                        )
                    }
                }

                // Offene Posten Details
                if !offenePosten.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Offene Posten Details")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.horizontal)

                        GroupBox {
                            VStack(alignment: .leading, spacing: 10) {
                                let offeneEinnahmen = einnahmen.filter { $0.einnahmeStatus == .rechnungErstellt }
                                let laufendeVermietungen = vermietungen.filter { $0.vermietungStatus == .laufend }

                                if !offeneEinnahmen.isEmpty {
                                    Text("Offene Rechnungen: \(offeneEinnahmen.count)")
                                        .font(.headline)
                                }

                                if !laufendeVermietungen.isEmpty {
                                    Text("Laufende Vermietungen: \(laufendeVermietungen.count)")
                                        .font(.headline)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .padding()
        }
    }
}

struct DashboardCard: View {
    let title: String
    let value: Double
    let color: Color
    let icon: String

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.title2)
                    Spacer()
                }

                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(value.formatted(.currency(code: "EUR")))
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    DashboardView()
        .modelContainer(for: [
            Einnahme.self,
            Ausgabe.self,
            Vermietung.self,
            Privatentnahme.self,
            Privateinlage.self
        ])
}
