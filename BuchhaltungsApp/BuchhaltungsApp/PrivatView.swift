import SwiftUI
import SwiftData

struct PrivatView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Privatentnahme.datum, order: .reverse) private var privatentnahmen: [Privatentnahme]
    @Query(sort: \Privateinlage.datum, order: .reverse) private var privateinlagen: [Privateinlage]
    @State private var showingEntnahmeSheet = false
    @State private var showingEinlageSheet = false

    private var gesamtEntnahmen: Double {
        privatentnahmen.reduce(0) { $0 + $1.betrag }
    }

    private var gesamtEinlagen: Double {
        privateinlagen.reduce(0) { $0 + $1.betrag }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Statistik-Header
            HStack(spacing: 20) {
                StatCard(title: "Privatentnahmen", value: gesamtEntnahmen, color: .pink)
                StatCard(title: "Privateinlagen", value: gesamtEinlagen, color: .teal)
                StatCard(title: "Saldo", value: gesamtEinlagen - gesamtEntnahmen, color: .blue)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // Tabs für Entnahmen und Einlagen
            TabView {
                // Privatentnahmen Tab
                VStack {
                    if privatentnahmen.isEmpty {
                        VStack {
                            Spacer()
                            Text("Keine Privatentnahmen")
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                    } else {
                        Table(privatentnahmen) {
                            TableColumn("Datum") { entnahme in
                                Text(entnahme.datum.formatted(date: .abbreviated, time: .omitted))
                            }
                            .width(min: 100, ideal: 120)

                            TableColumn("Beschreibung") { entnahme in
                                Text(entnahme.beschreibung)
                            }
                            .width(min: 200, ideal: 300)

                            TableColumn("Betrag") { entnahme in
                                Text(entnahme.betrag.formatted(.currency(code: "EUR")))
                                    .fontWeight(.semibold)
                                    .foregroundColor(.pink)
                            }
                            .width(min: 120, ideal: 150)

                            TableColumn("Aktionen") { entnahme in
                                Button(action: {
                                    deleteEntnahme(entnahme)
                                }) {
                                    Image(systemName: "trash")
                                        .foregroundColor(.red)
                                }
                                .buttonStyle(.borderless)
                            }
                            .width(min: 60, ideal: 80)
                        }
                    }
                }
                .tabItem {
                    Label("Privatentnahmen", systemImage: "person.crop.circle.badge.minus")
                }

                // Privateinlagen Tab
                VStack {
                    if privateinlagen.isEmpty {
                        VStack {
                            Spacer()
                            Text("Keine Privateinlagen")
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                    } else {
                        Table(privateinlagen) {
                            TableColumn("Datum") { einlage in
                                Text(einlage.datum.formatted(date: .abbreviated, time: .omitted))
                            }
                            .width(min: 100, ideal: 120)

                            TableColumn("Beschreibung") { einlage in
                                Text(einlage.beschreibung)
                            }
                            .width(min: 200, ideal: 300)

                            TableColumn("Betrag") { einlage in
                                Text(einlage.betrag.formatted(.currency(code: "EUR")))
                                    .fontWeight(.semibold)
                                    .foregroundColor(.teal)
                            }
                            .width(min: 120, ideal: 150)

                            TableColumn("Typ") { einlage in
                                if einlage.automatischErstellt {
                                    Text("Automatisch")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                } else {
                                    Text("Manuell")
                                        .font(.caption)
                                }
                            }
                            .width(min: 80, ideal: 100)

                            TableColumn("Aktionen") { einlage in
                                if !einlage.automatischErstellt {
                                    Button(action: {
                                        deleteEinlage(einlage)
                                    }) {
                                        Image(systemName: "trash")
                                            .foregroundColor(.red)
                                    }
                                    .buttonStyle(.borderless)
                                } else {
                                    Text("-")
                                        .foregroundColor(.secondary)
                                }
                            }
                            .width(min: 60, ideal: 80)
                        }
                    }
                }
                .tabItem {
                    Label("Privateinlagen", systemImage: "person.crop.circle.badge.plus")
                }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button(action: {
                    showingEntnahmeSheet = true
                }) {
                    Label("Neue Entnahme", systemImage: "minus.circle")
                }

                Button(action: {
                    showingEinlageSheet = true
                }) {
                    Label("Neue Einlage", systemImage: "plus.circle")
                }
            }
        }
        .sheet(isPresented: $showingEntnahmeSheet) {
            PrivatentnahmeFormView()
        }
        .sheet(isPresented: $showingEinlageSheet) {
            PrivateinlageFormView()
        }
    }

    private func deleteEntnahme(_ entnahme: Privatentnahme) {
        modelContext.delete(entnahme)
        try? modelContext.save()
    }

    private func deleteEinlage(_ einlage: Privateinlage) {
        modelContext.delete(einlage)
        try? modelContext.save()
    }
}

struct PrivatentnahmeFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var datum = Date()
    @State private var betrag = 0.0
    @State private var beschreibung = ""
    @State private var automatischEinlageErstellen = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Privatentnahme") {
                    DatePicker("Datum", selection: $datum, displayedComponents: .date)

                    TextField("Beschreibung", text: $beschreibung)

                    HStack {
                        Text("Betrag")
                        Spacer()
                        TextField("Betrag", value: $betrag, format: .currency(code: "EUR"))
                            .multilineTextAlignment(.trailing)
                            .frame(width: 150)
                    }
                }

                Section {
                    Toggle("Automatisch Privateinlage erstellen", isOn: $automatischEinlageErstellen)

                    if automatischEinlageErstellen {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "info.circle")
                                    .foregroundColor(.blue)
                                Text("Automatische Privateinlage")
                                    .fontWeight(.semibold)
                            }
                            Text("Es wird automatisch eine Privateinlage in Höhe von \(betrag.formatted(.currency(code: "EUR"))) erstellt. Dies stellt sicher, dass Privatentnahmen nicht im geschäftlichen Umsatz verrechnet werden.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle("Neue Privatentnahme")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        saveEntnahme()
                    }
                    .disabled(beschreibung.isEmpty || betrag <= 0)
                }
            }
        }
        .frame(minWidth: 500, minHeight: 400)
    }

    private func saveEntnahme() {
        // Privatentnahme erstellen
        let entnahme = Privatentnahme(
            datum: datum,
            betrag: betrag,
            beschreibung: beschreibung
        )
        modelContext.insert(entnahme)

        // Automatisch Privateinlage erstellen
        if automatischEinlageErstellen {
            let einlage = Privateinlage(
                datum: datum,
                betrag: betrag,
                beschreibung: "Automatische Einlage für Entnahme: \(beschreibung)",
                automatischErstellt: true
            )
            modelContext.insert(einlage)
        }

        try? modelContext.save()
        dismiss()
    }
}

struct PrivateinlageFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var datum = Date()
    @State private var betrag = 0.0
    @State private var beschreibung = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Privateinlage") {
                    DatePicker("Datum", selection: $datum, displayedComponents: .date)

                    TextField("Beschreibung", text: $beschreibung)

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
            .navigationTitle("Neue Privateinlage")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        saveEinlage()
                    }
                    .disabled(beschreibung.isEmpty || betrag <= 0)
                }
            }
        }
        .frame(minWidth: 500, minHeight: 400)
    }

    private func saveEinlage() {
        let einlage = Privateinlage(
            datum: datum,
            betrag: betrag,
            beschreibung: beschreibung,
            automatischErstellt: false
        )
        modelContext.insert(einlage)

        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    PrivatView()
        .modelContainer(for: [
            Privatentnahme.self,
            Privateinlage.self
        ])
}
