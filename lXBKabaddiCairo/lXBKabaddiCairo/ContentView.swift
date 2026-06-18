import SwiftUI

struct ContentView: View {
    @State private var selectedTab = AppTab.home

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tag(AppTab.home)
                .tabItem { Label("Home", systemImage: "house.fill") }
            MatchCenterView()
                .tag(AppTab.match)
                .tabItem { Label("Match", systemImage: "sportscourt.fill") }
            PlayersView()
                .tag(AppTab.players)
                .tabItem { Label("Players", systemImage: "person.3.fill") }
            TournamentsView()
                .tag(AppTab.tournaments)
                .tabItem { Label("Tournaments", systemImage: "trophy.fill") }
            AcademyView()
                .tag(AppTab.academy)
                .tabItem { Label("Academy", systemImage: "graduationcap.fill") }
        }
        .tint(.ixElectric)
        .onAppear {
            LXBFirebase.logScreen(selectedTab.rawValue)
            LXBFirebase.logEvent("lxb_app_open")
        }
        .onChange(of: selectedTab) { _, newTab in
            LXBFirebase.logScreen(newTab.rawValue)
        }
    }
}

private enum AppTab: String {
    case home = "Home"
    case match = "Match Center"
    case players = "Players"
    case tournaments = "Tournaments"
    case academy = "Academy"
}
