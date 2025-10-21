import SwiftUI
import SwiftData

@main
struct BuchhaltungsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            Einnahme.self,
            Ausgabe.self,
            Vermietung.self,
            InventarArtikel.self,
            Privatentnahme.self,
            Privateinlage.self
        ])
    }
}
