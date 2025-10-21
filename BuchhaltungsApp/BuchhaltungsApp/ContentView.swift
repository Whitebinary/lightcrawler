import SwiftUI

enum NavigationItem: String, CaseIterable {
    case dashboard = "Dashboard"
    case einnahmen = "Einnahmen"
    case ausgaben = "Ausgaben"
    case vermietung = "Vermietung"
    case inventar = "Inventar"
    case privat = "Privat"
    case kassenbuch = "Kassenbuch"
    case euer = "EÜR"
    case ustva = "UStVA"

    var icon: String {
        switch self {
        case .dashboard: return "chart.pie.fill"
        case .einnahmen: return "arrow.down.circle.fill"
        case .ausgaben: return "arrow.up.circle.fill"
        case .vermietung: return "building.2.fill"
        case .inventar: return "shippingbox.fill"
        case .privat: return "person.circle.fill"
        case .kassenbuch: return "book.fill"
        case .euer: return "doc.text.fill"
        case .ustva: return "percent"
        }
    }
}

struct ContentView: View {
    @State private var selectedItem: NavigationItem = .dashboard

    var body: some View {
        NavigationSplitView {
            List(NavigationItem.allCases, id: \.self, selection: $selectedItem) { item in
                Label(item.rawValue, systemImage: item.icon)
                    .tag(item)
            }
            .navigationTitle("Buchhaltung")
        } detail: {
            Group {
                switch selectedItem {
                case .dashboard:
                    DashboardView()
                case .einnahmen:
                    EinnahmenView()
                case .ausgaben:
                    AusgabenView()
                case .vermietung:
                    VermietungView()
                case .inventar:
                    InventarView()
                case .privat:
                    PrivatView()
                case .kassenbuch:
                    KassenbuchView()
                case .euer:
                    EUERView()
                case .ustva:
                    UStVAView()
                }
            }
            .navigationTitle(selectedItem.rawValue)
        }
    }
}

#Preview {
    ContentView()
}
