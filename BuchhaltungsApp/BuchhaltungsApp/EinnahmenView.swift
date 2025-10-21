import SwiftUI
import SwiftData

struct EinnahmenView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Einnahme.datum, order: .reverse) private var einnahmen: [Einnahme]
    @State private var showingAddSheet = false
    @State private var selectedEinnahme: Einnahme?

    private var gesamtbetrag: Double {
        einnahmen.reduce(0) { $0 + $1.betrag }
    }

    private var bezahlteEinnahmen: Double {
        einnahmen.filter { $0.einnahmeStatus == .bezahlt }.reduce(0) { $0 + $1.betrag }
    }

    private var offeneRechnungen: Double {
        einnahmen.filter { $0.einnahmeStatus == .rechnungErstellt }.reduce(0) { $0 + $1.betrag }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Statistik-Header
            HStack(spacing: 20) {
                StatCard(title: "Gesamt", value: gesamtbetrag, color: .blue)
                StatCard(title: "Bezahlt", value: bezahlteEinnahmen, color: .green)
                StatCard(title: "Offen", value: offeneRechnungen, color: .orange)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // Tabelle
            Table(einnahmen) {
                TableColumn("Datum") { einnahme in
                    Text(einnahme.datum.formatted(date: .abbreviated, time: .omitted))
                }
                .width(min: 100, ideal: 120)

                TableColumn("Beschreibung") { einnahme in
                    Text(einnahme.beschreibung)
                }
                .width(min: 150, ideal: 250)

                TableColumn("Kategorie") { einnahme in
                    Text(einnahme.einnahmeKategorie.rawValue)
                }
                .width(min: 100, ideal: 150)

                TableColumn("Netto") { einnahme in
                    Text(einnahme.nettobetrag.formatted(.currency(code: "EUR")))
                }
                .width(min: 100, ideal: 120)

                TableColumn("MwSt") { einnahme in
                    Text("\(einnahme.steuer.formatted(.number.precision(.fractionLength(0))))%")
                }
                .width(min: 60, ideal: 80)

                TableColumn("Betrag") { einnahme in
                    Text(einnahme.betrag.formatted(.currency(code: "EUR")))
                        .fontWeight(.semibold)
                }
                .width(min: 100, ideal: 120)

                TableColumn("Status") { einnahme in
                    StatusBadge(status: einnahme.einnahmeStatus)
                }
                .width(min: 120, ideal: 150)

                TableColumn("Aktionen") { einnahme in
                    HStack(spacing: 8) {
                        Button(action: {
                            selectedEinnahme = einnahme
                        }) {
                            Image(systemName: "pencil")
                        }
                        .buttonStyle(.borderless)

                        Button(action: {
                            deleteEinnahme(einnahme)
                        }) {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(.borderless)
                    }
                }
                .width(min: 80, ideal: 100)
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: {
                    showingAddSheet = true
                }) {
                    Label("Neue Einnahme", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            EinnahmeFormView(einnahme: nil)
        }
        .sheet(item: $selectedEinnahme) { einnahme in
            EinnahmeFormView(einnahme: einnahme)
        }
    }

    private func deleteEinnahme(_ einnahme: Einnahme) {
        modelContext.delete(einnahme)
        try? modelContext.save()
    }
}

struct EinnahmeFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let einnahme: Einnahme?

    @State private var datum: Date
    @State private var beschreibung: String
    @State private var betrag: Double
    @State private var steuer: Double
    @State private var kategorie: EinnahmeKategorie
    @State private var status: EinnahmeStatus

    init(einnahme: Einnahme?) {
        self.einnahme = einnahme
        _datum = State(initialValue: einnahme?.datum ?? Date())
        _beschreibung = State(initialValue: einnahme?.beschreibung ?? "")
        _betrag = State(initialValue: einnahme?.betrag ?? 0.0)
        _steuer = State(initialValue: einnahme?.steuer ?? 19.0)
        _kategorie = State(initialValue: einnahme?.einnahmeKategorie ?? .warenverkauf)
        _status = State(initialValue: einnahme?.einnahmeStatus ?? .rechnungErstellt)
    }

    private var nettobetrag: Double {
        betrag / (1 + steuer / 100)
    }

    private var steuerbetrag: Double {
        betrag - nettobetrag
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Allgemeine Informationen") {
                    DatePicker("Datum", selection: $datum, displayedComponents: .date)

                    TextField("Beschreibung", text: $beschreibung)

                    Picker("Kategorie", selection: $kategorie) {
                        ForEach(EinnahmeKategorie.allCases, id: \.self) { kategorie in
                            Text(kategorie.rawValue).tag(kategorie)
                        }
                    }

                    Picker("Status", selection: $status) {
                        ForEach(EinnahmeStatus.allCases, id: \.self) { status in
                            Text(status.rawValue).tag(status)
                        }
                    }
                }

                Section("Finanzielle Details") {
                    HStack {
                        Text("Bruttobetrag")
                        Spacer()
                        TextField("Betrag", value: $betrag, format: .currency(code: "EUR"))
                            .multilineTextAlignment(.trailing)
                            .frame(width: 150)
                    }

                    Picker("Steuersatz", selection: $steuer) {
                        Text("0%").tag(0.0)
                        Text("7%").tag(7.0)
                        Text("19%").tag(19.0)
                    }

                    HStack {
                        Text("Nettobetrag")
                        Spacer()
                        Text(nettobetrag.formatted(.currency(code: "EUR")))
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("MwSt-Betrag")
                        Spacer()
                        Text(steuerbetrag.formatted(.currency(code: "EUR")))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle(einnahme == nil ? "Neue Einnahme" : "Einnahme bearbeiten")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        saveEinnahme()
                    }
                    .disabled(beschreibung.isEmpty || betrag <= 0)
                }
            }
        }
        .frame(minWidth: 500, minHeight: 500)
    }

    private func saveEinnahme() {
        if let existingEinnahme = einnahme {
            // Bearbeiten
            existingEinnahme.datum = datum
            existingEinnahme.beschreibung = beschreibung
            existingEinnahme.betrag = betrag
            existingEinnahme.steuer = steuer
            existingEinnahme.kategorie = kategorie.rawValue
            existingEinnahme.status = status.rawValue
        } else {
            // Neu erstellen
            let neueEinnahme = Einnahme(
                datum: datum,
                beschreibung: beschreibung,
                betrag: betrag,
                steuer: steuer,
                kategorie: kategorie,
                status: status
            )
            modelContext.insert(neueEinnahme)
        }

        try? modelContext.save()
        dismiss()
    }
}

struct StatusBadge: View {
    let status: EinnahmeStatus

    var body: some View {
        Text(status.rawValue)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(status == .bezahlt ? Color.green.opacity(0.2) : Color.orange.opacity(0.2))
            .foregroundColor(status == .bezahlt ? .green : .orange)
            .cornerRadius(8)
    }
}

struct StatCard: View {
    let title: String
    let value: Double
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value.formatted(.currency(code: "EUR")))
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(NSColor.textBackgroundColor))
        .cornerRadius(8)
    }
}

#Preview {
    EinnahmenView()
        .modelContainer(for: Einnahme.self)
}
