import SwiftUI
import SwiftData

struct InventarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \InventarArtikel.artikel) private var artikel: [InventarArtikel]
    @State private var showingAddSheet = false
    @State private var selectedArtikel: InventarArtikel?

    private var gesamtwert: Double {
        artikel.reduce(0) { $0 + $1.gesamtpreis }
    }

    private var gesamtstueckzahl: Int {
        artikel.reduce(0) { $0 + $1.stueckzahl }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Statistik-Header
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Gesamtwert")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(gesamtwert.formatted(.currency(code: "EUR")))
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(NSColor.textBackgroundColor))
                .cornerRadius(8)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Gesamtartikel")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(artikel.count)")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(NSColor.textBackgroundColor))
                .cornerRadius(8)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Gesamtstückzahl")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(gesamtstueckzahl)")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.orange)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(NSColor.textBackgroundColor))
                .cornerRadius(8)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // Tabelle
            Table(artikel) {
                TableColumn("Artikel") { artikel in
                    Text(artikel.artikel)
                }
                .width(min: 150, ideal: 250)

                TableColumn("Kategorie") { artikel in
                    Text(artikel.kategorie)
                }
                .width(min: 120, ideal: 180)

                TableColumn("Preis/Stück") { artikel in
                    Text(artikel.preisProStueck.formatted(.currency(code: "EUR")))
                }
                .width(min: 100, ideal: 120)

                TableColumn("Stückzahl") { artikel in
                    Text("\(artikel.stueckzahl)")
                        .fontWeight(.medium)
                }
                .width(min: 80, ideal: 100)

                TableColumn("Gesamtpreis") { artikel in
                    Text(artikel.gesamtpreis.formatted(.currency(code: "EUR")))
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                .width(min: 100, ideal: 120)

                TableColumn("Aktionen") { artikel in
                    HStack(spacing: 8) {
                        Button(action: {
                            selectedArtikel = artikel
                        }) {
                            Image(systemName: "pencil")
                        }
                        .buttonStyle(.borderless)

                        Button(action: {
                            deleteArtikel(artikel)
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
                    Label("Neuer Artikel", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            InventarFormView(artikel: nil)
        }
        .sheet(item: $selectedArtikel) { artikel in
            InventarFormView(artikel: artikel)
        }
    }

    private func deleteArtikel(_ artikel: InventarArtikel) {
        modelContext.delete(artikel)
        try? modelContext.save()
    }
}

struct InventarFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let artikel: InventarArtikel?

    @State private var artikelName: String
    @State private var kategorie: String
    @State private var preisProStueck: Double
    @State private var stueckzahl: Int

    init(artikel: InventarArtikel?) {
        self.artikel = artikel
        _artikelName = State(initialValue: artikel?.artikel ?? "")
        _kategorie = State(initialValue: artikel?.kategorie ?? "")
        _preisProStueck = State(initialValue: artikel?.preisProStueck ?? 0.0)
        _stueckzahl = State(initialValue: artikel?.stueckzahl ?? 0)
    }

    private var gesamtpreis: Double {
        Double(stueckzahl) * preisProStueck
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Artikelinformationen") {
                    TextField("Artikel", text: $artikelName)

                    TextField("Kategorie", text: $kategorie)
                }

                Section("Mengen und Preise") {
                    HStack {
                        Text("Preis pro Stück")
                        Spacer()
                        TextField("Preis", value: $preisProStueck, format: .currency(code: "EUR"))
                            .multilineTextAlignment(.trailing)
                            .frame(width: 150)
                    }

                    Stepper("Stückzahl: \(stueckzahl)", value: $stueckzahl, in: 0...999999)

                    HStack {
                        Text("Gesamtpreis")
                        Spacer()
                        Text(gesamtpreis.formatted(.currency(code: "EUR")))
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle(artikel == nil ? "Neuer Artikel" : "Artikel bearbeiten")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        saveArtikel()
                    }
                    .disabled(artikelName.isEmpty || kategorie.isEmpty || preisProStueck <= 0)
                }
            }
        }
        .frame(minWidth: 500, minHeight: 400)
    }

    private func saveArtikel() {
        if let existingArtikel = artikel {
            // Bearbeiten
            existingArtikel.artikel = artikelName
            existingArtikel.kategorie = kategorie
            existingArtikel.preisProStueck = preisProStueck
            existingArtikel.stueckzahl = stueckzahl
        } else {
            // Neu erstellen
            let neuerArtikel = InventarArtikel(
                artikel: artikelName,
                kategorie: kategorie,
                preisProStueck: preisProStueck,
                stueckzahl: stueckzahl
            )
            modelContext.insert(neuerArtikel)
        }

        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    InventarView()
        .modelContainer(for: InventarArtikel.self)
}
