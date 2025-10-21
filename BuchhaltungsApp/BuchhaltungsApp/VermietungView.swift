import SwiftUI
import SwiftData

struct VermietungView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Vermietung.startzeit, order: .reverse) private var vermietungen: [Vermietung]
    @State private var showingAddSheet = false
    @State private var selectedVermietung: Vermietung?

    private var gesamtbetrag: Double {
        vermietungen.reduce(0) { $0 + $1.betrag }
    }

    private var laufendeBetrag: Double {
        vermietungen.filter { $0.vermietungStatus == .laufend }.reduce(0) { $0 + $1.betrag }
    }

    private var bezahltBetrag: Double {
        vermietungen.filter { $0.vermietungStatus == .bezahlt }.reduce(0) { $0 + $1.betrag }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Statistik-Header
            HStack(spacing: 20) {
                StatCard(title: "Gesamt", value: gesamtbetrag, color: .blue)
                StatCard(title: "Laufend", value: laufendeBetrag, color: .orange)
                StatCard(title: "Bezahlt", value: bezahltBetrag, color: .green)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // Tabelle
            Table(vermietungen) {
                TableColumn("Start") { vermietung in
                    Text(vermietung.startzeit.formatted(date: .abbreviated, time: .omitted))
                }
                .width(min: 100, ideal: 120)

                TableColumn("Name") { vermietung in
                    Text(vermietung.name)
                }
                .width(min: 120, ideal: 180)

                TableColumn("Equipment") { vermietung in
                    Text(vermietung.equipment)
                        .lineLimit(2)
                }
                .width(min: 150, ideal: 200)

                TableColumn("Dauer") { vermietung in
                    Text("\(vermietung.dauerInMonaten) Monat(e)")
                }
                .width(min: 80, ideal: 100)

                TableColumn("Ende") { vermietung in
                    Text(vermietung.endzeitpunkt.formatted(date: .abbreviated, time: .omitted))
                }
                .width(min: 100, ideal: 120)

                TableColumn("Betrag") { vermietung in
                    Text(vermietung.betrag.formatted(.currency(code: "EUR")))
                        .fontWeight(.semibold)
                }
                .width(min: 100, ideal: 120)

                TableColumn("Status") { vermietung in
                    VermietungStatusBadge(status: vermietung.vermietungStatus)
                }
                .width(min: 100, ideal: 120)

                TableColumn("Aktionen") { vermietung in
                    HStack(spacing: 8) {
                        Button(action: {
                            selectedVermietung = vermietung
                        }) {
                            Image(systemName: "pencil")
                        }
                        .buttonStyle(.borderless)

                        Button(action: {
                            deleteVermietung(vermietung)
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
                    Label("Neue Vermietung", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            VermietungFormView(vermietung: nil)
        }
        .sheet(item: $selectedVermietung) { vermietung in
            VermietungFormView(vermietung: vermietung)
        }
    }

    private func deleteVermietung(_ vermietung: Vermietung) {
        modelContext.delete(vermietung)
        try? modelContext.save()
    }
}

struct VermietungFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let vermietung: Vermietung?

    @State private var startzeit: Date
    @State private var name: String
    @State private var equipment: String
    @State private var dauerInMonaten: Int
    @State private var betrag: Double
    @State private var status: VermietungStatus

    init(vermietung: Vermietung?) {
        self.vermietung = vermietung
        _startzeit = State(initialValue: vermietung?.startzeit ?? Date())
        _name = State(initialValue: vermietung?.name ?? "")
        _equipment = State(initialValue: vermietung?.equipment ?? "")
        _dauerInMonaten = State(initialValue: vermietung?.dauerInMonaten ?? 1)
        _betrag = State(initialValue: vermietung?.betrag ?? 0.0)
        _status = State(initialValue: vermietung?.vermietungStatus ?? .laufend)
    }

    private var endzeitpunkt: Date {
        Calendar.current.date(byAdding: .month, value: dauerInMonaten, to: startzeit) ?? startzeit
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Allgemeine Informationen") {
                    DatePicker("Startdatum", selection: $startzeit, displayedComponents: .date)

                    TextField("Name", text: $name)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Equipment")
                            .font(.headline)
                        TextEditor(text: $equipment)
                            .frame(height: 80)
                            .border(Color.secondary.opacity(0.2), width: 1)
                    }

                    Stepper("Dauer: \(dauerInMonaten) Monat(e)", value: $dauerInMonaten, in: 1...120)

                    HStack {
                        Text("Enddatum")
                        Spacer()
                        Text(endzeitpunkt.formatted(date: .abbreviated, time: .omitted))
                            .foregroundColor(.secondary)
                    }

                    Picker("Status", selection: $status) {
                        ForEach(VermietungStatus.allCases, id: \.self) { status in
                            Text(status.rawValue).tag(status)
                        }
                    }
                }

                Section("Finanzielle Details") {
                    HStack {
                        Text("Betrag")
                        Spacer()
                        TextField("Betrag", value: $betrag, format: .currency(code: "EUR"))
                            .multilineTextAlignment(.trailing)
                            .frame(width: 150)
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle(vermietung == nil ? "Neue Vermietung" : "Vermietung bearbeiten")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        saveVermietung()
                    }
                    .disabled(name.isEmpty || betrag <= 0)
                }
            }
        }
        .frame(minWidth: 500, minHeight: 500)
    }

    private func saveVermietung() {
        if let existingVermietung = vermietung {
            // Bearbeiten
            existingVermietung.startzeit = startzeit
            existingVermietung.name = name
            existingVermietung.equipment = equipment
            existingVermietung.dauerInMonaten = dauerInMonaten
            existingVermietung.betrag = betrag
            existingVermietung.status = status.rawValue
        } else {
            // Neu erstellen
            let neueVermietung = Vermietung(
                startzeit: startzeit,
                name: name,
                equipment: equipment,
                dauerInMonaten: dauerInMonaten,
                betrag: betrag,
                status: status
            )
            modelContext.insert(neueVermietung)
        }

        try? modelContext.save()
        dismiss()
    }
}

struct VermietungStatusBadge: View {
    let status: VermietungStatus

    var body: some View {
        Text(status.rawValue)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .foregroundColor(textColor)
            .cornerRadius(8)
    }

    private var backgroundColor: Color {
        switch status {
        case .laufend: return Color.orange.opacity(0.2)
        case .beendet: return Color.gray.opacity(0.2)
        case .bezahlt: return Color.green.opacity(0.2)
        }
    }

    private var textColor: Color {
        switch status {
        case .laufend: return .orange
        case .beendet: return .gray
        case .bezahlt: return .green
        }
    }
}

#Preview {
    VermietungView()
        .modelContainer(for: Vermietung.self)
}
