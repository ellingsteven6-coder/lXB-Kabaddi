import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: LeagueStore
    @State private var activeSheet: HomeAction?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    HeroHeader(eyebrow: "lXB Kabaddi Cairo", title: "Today's Kabaddi", subtitle: "Local league control room for Egypt clubs")

                    PremiumCard {
                        VStack(spacing: 18) {
                            HStack(alignment: .center) {
                                TeamBadge(name: "Cairo Falcons", symbol: "bolt.fill", color: .ixElectric)
                                Spacer()
                                VStack(spacing: 4) {
                                    Text("20:00")
                                        .font(.system(size: 30, weight: .black, design: .rounded))
                                        .foregroundStyle(Color.ixNavy)
                                    Text("NEXT MATCH")
                                        .font(.system(size: 11, weight: .heavy))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                TeamBadge(name: "Alexandria Tigers", symbol: "flame.fill", color: .orange)
                            }
                            Text("Cairo Indoor Hall")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.secondary)
                        }
                    }

                    SectionHeader(title: "Quick Actions", action: nil)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ActionButton(title: "Start Match", icon: "play.fill") {
                            store.startMatch()
                            activeSheet = .match
                        }
                        ActionButton(title: "Raid Timer", icon: "timer") {
                            store.resetRaidTimer()
                            activeSheet = .timer
                        }
                        ActionButton(title: "Add Player", icon: "person.fill.badge.plus") {
                            activeSheet = .player
                        }
                        ActionButton(title: "Create Tournament", icon: "plus.rectangle.on.rectangle") {
                            activeSheet = .tournament
                        }
                    }

                    PremiumCard {
                        VStack(spacing: 16) {
                            SectionHeader(title: "Club Ranking", action: "Top 5")
                            ForEach(Array(store.clubs.enumerated()), id: \.element.id) { index, club in
                                HStack(spacing: 14) {
                                    Text("\(index + 1)")
                                        .font(.system(size: 15, weight: .black))
                                        .foregroundStyle(.white)
                                        .frame(width: 32, height: 32)
                                        .background(club.color)
                                        .clipShape(Circle())
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(club.name)
                                            .font(.system(size: 15, weight: .heavy))
                                            .foregroundStyle(Color.ixNavy)
                                        Text("\(club.city) - \(club.wins) wins")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("\(club.points)")
                                        .font(.system(size: 20, weight: .black, design: .rounded))
                                        .foregroundStyle(Color.ixElectric)
                                }
                                if club.id != store.clubs.last?.id { Divider() }
                            }
                        }
                    }

                    PremiumCard {
                        VStack(alignment: .leading, spacing: 14) {
                            SectionHeader(title: "Recent Activity", action: nil)
                            ForEach(store.recentActivities, id: \.self) { activity in
                                ActivityRow(icon: icon(for: activity), title: title(for: activity), detail: detail(for: activity))
                            }
                        }
                    }
                }
                .padding(20)
            }
            .ixScreen()
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $activeSheet) { sheet in
                switch sheet {
                case .match:
                    HomeMatchSheet()
                        .environmentObject(store)
                case .timer:
                    HomeRaidTimerSheet()
                        .environmentObject(store)
                case .player:
                    AddPlayerSheet()
                        .environmentObject(store)
                case .tournament:
                    CreateTournamentSheet()
                        .environmentObject(store)
                }
            }
        }
    }

    private func icon(for activity: String) -> String {
        if activity.contains("Tournament") { return "trophy.fill" }
        if activity.contains("player") { return "person.crop.circle.badge.plus" }
        if activity.contains("Raid") { return "timer" }
        return "checkmark.seal.fill"
    }

    private func title(for activity: String) -> String {
        activity.components(separatedBy: " - ").first ?? activity
    }

    private func detail(for activity: String) -> String {
        let parts = activity.components(separatedBy: " - ")
        return parts.dropFirst().joined(separator: " - ")
    }
}

private enum HomeAction: String, Identifiable {
    case match
    case timer
    case player
    case tournament

    var id: String { rawValue }
}

private struct TeamBadge: View {
    let name: String
    let symbol: String
    let color: Color

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle().fill(color.opacity(0.14)).frame(width: 72, height: 72)
                Image(systemName: symbol)
                    .font(.system(size: 30, weight: .black))
                    .foregroundStyle(color)
            }
            Text(name)
                .font(.system(size: 13, weight: .heavy))
                .foregroundStyle(Color.ixNavy)
                .multilineTextAlignment(.center)
                .frame(width: 92)
        }
    }
}

private struct ActivityRow: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.ixElectric)
                .frame(width: 38, height: 38)
                .background(Color.ixLight)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 15, weight: .heavy)).foregroundStyle(Color.ixNavy)
                Text(detail).font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary)
            }
            Spacer()
        }
    }
}

private struct HomeMatchSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: LeagueStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HeroHeader(eyebrow: "Live Match", title: "\(store.teamA) vs \(store.teamB)", subtitle: "Started from Home quick actions")
                    LiveMatchPanel()
                }
                .padding(20)
            }
            .ixScreen()
            .navigationTitle("Start Match")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }
}

private struct HomeRaidTimerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: LeagueStore
    @State private var running = false
    @State private var progress = 1.0
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                HeroHeader(eyebrow: "Raid Timer", title: "24 Second Raid", subtitle: "Standalone training clock from Home")

                PremiumCard {
                    VStack(spacing: 22) {
                        ZStack {
                            Circle()
                                .stroke(Color.ixLight, lineWidth: 18)
                            Circle()
                                .trim(from: 0, to: progress)
                                .stroke(AngularGradient(colors: [.ixElectric, .white, .ixElectric], center: .center), style: StrokeStyle(lineWidth: 18, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .shadow(color: .ixElectric.opacity(0.45), radius: 16)
                            VStack(spacing: 3) {
                                Text("\(store.raidSeconds)")
                                    .font(.system(size: 76, weight: .black, design: .rounded))
                                    .foregroundStyle(Color.ixNavy)
                                Text(running ? "LIVE RAID" : "READY")
                                    .font(.system(size: 12, weight: .heavy))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(width: 230, height: 230)
                        .onReceive(timer) { _ in
                            guard running else { return }
                            if store.raidSeconds > 0 {
                                store.raidSeconds -= 1
                                withAnimation(.linear(duration: 0.8)) {
                                    progress = Double(store.raidSeconds) / 24.0
                                }
                            } else {
                                running = false
                                store.addEvent("Raid Clock Expired", points: 0)
                            }
                        }

                        HStack(spacing: 12) {
                            ActionButton(title: running ? "Pause" : "Start", icon: running ? "pause.fill" : "play.fill") {
                                running.toggle()
                            }
                            ActionButton(title: "Reset", icon: "arrow.clockwise") {
                                running = false
                                store.resetRaidTimer()
                                progress = 1
                            }
                        }
                    }
                }
                Spacer()
            }
            .padding(20)
            .ixScreen()
            .navigationTitle("Raid Timer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }
}

private struct AddPlayerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: LeagueStore
    @State private var name = ""
    @State private var role = "Raider"
    @State private var club = "Cairo Falcons"
    private let roles = ["Raider", "Defender", "All-rounder", "Captain"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HeroHeader(eyebrow: "Players", title: "Add Player", subtitle: "Create a local roster profile offline")

                    PremiumCard {
                        VStack(alignment: .leading, spacing: 16) {
                            TextField("Player name", text: $name)
                                .textInputAutocapitalization(.words)
                                .font(.system(size: 17, weight: .bold))
                                .padding(14)
                                .background(Color.ixLight)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                            Picker("Role", selection: $role) {
                                ForEach(roles, id: \.self) { Text($0).tag($0) }
                            }
                            .pickerStyle(.segmented)

                            Picker("Club", selection: $club) {
                                ForEach(store.clubs.map(\.name), id: \.self) { Text($0).tag($0) }
                            }

                            ActionButton(title: "Save Player", icon: "checkmark.circle.fill") {
                                store.addPlayer(name: name, role: role, club: club)
                                dismiss()
                            }
                            .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            .opacity(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
                        }
                    }
                }
                .padding(20)
            }
            .ixScreen()
            .navigationTitle("Add Player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }
}

private struct CreateTournamentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: LeagueStore
    @State private var name = "Cairo Summer Cup"
    @State private var teamCount = "8 Teams"
    private let counts = ["4 Teams", "8 Teams", "16 Teams"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HeroHeader(eyebrow: "Tournaments", title: "Create Tournament", subtitle: "Generate a local kabaddi bracket")

                    PremiumCard {
                        VStack(alignment: .leading, spacing: 16) {
                            TextField("Tournament name", text: $name)
                                .textInputAutocapitalization(.words)
                                .font(.system(size: 17, weight: .bold))
                                .padding(14)
                                .background(Color.ixLight)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                            Picker("Teams", selection: $teamCount) {
                                ForEach(counts, id: \.self) { Text($0).tag($0) }
                            }
                            .pickerStyle(.segmented)

                            VStack(alignment: .leading, spacing: 10) {
                                Text("Bracket Preview")
                                    .font(.system(size: 16, weight: .black, design: .rounded))
                                    .foregroundStyle(Color.ixNavy)
                                ForEach(store.bracket.prefix(teamCount == "4 Teams" ? 2 : 3)) { round in
                                    HStack {
                                        Text(round.title)
                                            .font(.system(size: 13, weight: .heavy))
                                            .foregroundStyle(Color.ixNavy)
                                        Spacer()
                                        Text("\(round.fixtures.count) matches")
                                            .font(.system(size: 12, weight: .black))
                                            .foregroundStyle(Color.ixElectric)
                                    }
                                    .padding(12)
                                    .background(Color.ixLight)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                            }

                            ActionButton(title: "Create Tournament", icon: "trophy.fill") {
                                store.createTournament(name: name, teamCount: teamCount)
                                dismiss()
                            }
                        }
                    }
                }
                .padding(20)
            }
            .ixScreen()
            .navigationTitle("Tournament")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }
}
