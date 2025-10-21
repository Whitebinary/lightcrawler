import SwiftUI
import SwiftData

struct AusgabenView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Ausgabe.datum, order: .reverse) private var ausgaben: [Ausgabe]
    @State private var showingAddSheet = false
    @State private var selectedAusgabe: Ausgabe?

    private var gesamtbetrag: Double {
        ausgaben.reduce(0) { $0 + $1.betrag }
    }

    private var igErwerb: Double {
        ausgaben.filter { $0.innergemeinschaftlicherErwerb }.reduce(0) { $0 + $1.betrag }
    }

    private var normaleBetrag: Double {
        ausgaben.filter { !$0.innergemeinschaftlicherErwerb }.reduce(0) { $0 + $1.betrag }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Statistik-Header
            HStack(spacing: 20) {
                StatCard(title: "Gesamt", value: gesamtbetrag, color: .red)
                StatCard(title: "Normal", value: normaleBetrag, color: .orange)
                StatCard(title: "IG-Erwerb", value: igErwerb, color: .purple)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // Tabelle
            Table(ausgaben) {
                TableColumn("Datum") { ausgabe in
                    Text(ausgabe.datum.formatted(date: .abbreviated, time: .omitted))
                }
                .width(min: 100, ideal: 120)

                TableColumn("Beschreibung") { ausgabe in
                    Text(ausgabe.beschreibung)
                }
                .width(min: 150, ideal: 250)

                TableColumn("Kategorie") { ausgabe in
                    Text(ausgabe.ausgabenKategorie.rawValue)
                }
                .width(min: 100, ideal: 150)

                TableColumn("Netto") { ausgabe in
                    Text(ausgabe.nettobetrag.formatted(.currency(code: "EUR")))
                }
                .width(min: 100, ideal: 120)

                TableColumn("MwSt") { ausgabe in
                    Text("\(ausgabe.steuersatz.formatted(.number.precision(.fractionLength(0))))%")
                }
                .width(min: 60, ideal: 80)

                TableColumn("Betrag") { ausgabe in
                    Text(ausgabe.betrag.formatted(.currency(code: "EUR")))
                        .fontWeight(.semibold)
                }
                .width(min: 100, ideal: 120)

                TableColumn("IG-Erwerb") { ausgabe in
                    if ausgabe.innergemeinschaftlicherErwerb {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.purple)
                    } else {
                        Image(systemName: "circle")
                            .foregroundColor(.secondary)
                    }
                }
                .width(min: 80, ideal: 100)

                TableColumn("Aktionen") { ausgabe in
                    HStack(spacing: 8) {
                        Button(action: {
                            selectedAusgabe = ausgabe
                        }) {
                            Image(systemName: "pencil")
                        }
                        .buttonStyle(.borderless)

                        Button(action: {
                            deleteAusgabe(ausgabe)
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
                    Label("Neue Ausgabe", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AusgabeFormView(ausgabe: nil)
        }
        .sheet(item: $selectedAusgabe) { ausgabe in
            AusgabeFormView(ausgabe: ausgabe)
        }
    }

    private func deleteAusgabe(_ ausgabe: Ausgabe) {
        modelContext.delete(ausgabe)
        try? modelContext.save()
    }
}

struct AusgabeFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let ausgabe: Ausgabe?

    @State private var datum: Date
    @State private var betrag: Double
    @State private var kategorie: AusgabenKategorie
    @State private var beschreibung: String
    @State private var steuersatz: Double
    @State private var innergemeinschaftlicherErwerb: Bool

    init(ausgabe: Ausgabe?) {
        self.ausgabe = ausgabe
        _datum = State(initialValue: ausgabe?.datum ?? Date())
        _betrag = State(initialValue: ausgabe?.betrag ?? 0.0)
        _kategorie = State(initialValue: ausgabe?.ausgabenKategorie ?? .waren)
        _beschreibung = State(initialValue: ausgabe?.beschreibung ?? "")
        _steuersatz = State(initialValue: ausgabe?.steuersatz ?? 19.0)
        _innergemeinschaftlicherErwerb = State(initialValue: ausgabe?.innergemeinschaftlicherErwerb ?? false)
    }

    private var nettobetrag: Double {
        betrag / (1 + steuersatz / 100)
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
                        ForEach(AusgabenKategorie.allCases, id: \.self) { kategorie in
                            Text(kategorie.rawValue).tag(kategorie)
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

                    Picker("Steuersatz", selection: $steuersatz) {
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

                    Toggle("Innergemeinschaftlicher Erwerb", isOn: $innergemeinschaftlicherErwerb)
                }

                if innergemeinschaftlicherErwerb {
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "info.circle")
                                    .foregroundColor(.purple)
                                Text("Innergemeinschaftlicher Erwerb")
                                    .fontWeight(.semibold)
                            }
                            Text("Für diese Ausgabe muss Umsatzsteuer in der UStVA gezahlt werden.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle(ausgabe == nil ? "Neue Ausgabe" : "Ausgabe bearbeiten")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        saveAusgabe()
                    }
                    .disabled(beschreibung.isEmpty || betrag <= 0)
                }
            }
        }
        .frame(minWidth: 500, minHeight: 500)
    }

    private func saveAusgabe() {
        if let existingAusgabe = ausgabe {
            // Bearbeiten
            existingAusgabe.datum = datum
            existingAusgabe.betrag = betrag
            existingAusgabe.kategorie = kategorie.rawValue
            existingAusgabe.beschreibung = beschreibung
            existingAusgabe.steuersatz = steuersatz
            existingAusgabe.innergemeinschaftlicherErwerb = innergemeinschaftlicherErwerb
        } else {
            // Neu erstellen
            let neueAusgabe = Ausgabe(
                datum: datum,
                betrag: betrag,
                kategorie: kategorie,
                beschreibung: beschreibung,
                steuersatz: steuersatz,
                innergemeinschaftlicherErwerb: innergemeinschaftlicherErwerb
            )
            modelContext.insert(neueAusgabe)
        }

        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    AusgabenView()
        .modelContainer(for: Ausgabe.self)
}
