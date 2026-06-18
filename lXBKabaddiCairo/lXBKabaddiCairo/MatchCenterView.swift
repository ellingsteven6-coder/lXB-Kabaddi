import SwiftUI

struct MatchCenterView: View {
    @EnvironmentObject private var store: LeagueStore
    @State private var showLive = true
    private let formats = ["Friendly", "League", "Tournament"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    HeroHeader(eyebrow: "Match Center", title: "Live Control", subtitle: "Scoreboard, raid clock and event timeline")

                    PremiumCard {
                        VStack(spacing: 16) {
                            SectionHeader(title: "Create Match", action: nil)
                            Picker("Team A", selection: $store.teamA) {
                                ForEach(store.clubs.map(\.name), id: \.self) { Text($0).tag($0) }
                            }
                            Picker("Team B", selection: $store.teamB) {
                                ForEach(store.clubs.map(\.name), id: \.self) { Text($0).tag($0) }
                            }
                            Picker("Format", selection: $store.matchFormat) {
                                ForEach(formats, id: \.self) { Text($0).tag($0) }
                            }
                            .pickerStyle(.segmented)

                            ActionButton(title: "Start Match", icon: "play.circle.fill") {
                                showLive = true
                                store.addEvent("\(store.matchFormat) Started", points: 0)
                            }
                        }
                    }

                    if showLive {
                        LiveMatchPanel()
                    }
                }
                .padding(20)
            }
            .ixScreen()
        }
    }
}

struct LiveMatchPanel: View {
    @EnvironmentObject private var store: LeagueStore
    @State private var running = false
    @State private var ringProgress = 1.0
    @State private var scoringTeam = ""
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 18) {
            PremiumCard(padding: 0) {
                VStack(spacing: 22) {
                    HStack {
                        ScoreTeam(name: store.teamA, score: store.scoreA, alignment: .leading)
                        Text(":")
                            .font(.system(size: 44, weight: .black, design: .rounded))
                            .foregroundStyle(.white.opacity(0.55))
                        ScoreTeam(name: store.teamB, score: store.scoreB, alignment: .trailing)
                    }
                    .padding(22)
                }
                .background(IXTheme.blueGradient)
            }

            PremiumCard {
                VStack(spacing: 18) {
                    SectionHeader(title: "Raid Timer", action: running ? "LIVE" : "READY")
                    ZStack {
                        Circle()
                            .stroke(Color.ixLight, lineWidth: 18)
                        Circle()
                            .trim(from: 0, to: ringProgress)
                            .stroke(AngularGradient(colors: [.ixElectric, .white, .ixElectric], center: .center), style: StrokeStyle(lineWidth: 18, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .shadow(color: .ixElectric.opacity(0.45), radius: 16)
                        VStack(spacing: 2) {
                            Text("\(store.raidSeconds)")
                                .font(.system(size: 68, weight: .black, design: .rounded))
                                .foregroundStyle(Color.ixNavy)
                            Text("SECONDS")
                                .font(.system(size: 12, weight: .heavy))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(width: 210, height: 210)
                    .onReceive(timer) { _ in
                        guard running else { return }
                        if store.raidSeconds > 0 {
                            store.raidSeconds -= 1
                            withAnimation(.linear(duration: 0.8)) {
                                ringProgress = Double(store.raidSeconds) / 24.0
                            }
                        } else {
                            running = false
                            store.addEvent("Raid Clock Expired", points: 0)
                        }
                    }
                    HStack(spacing: 12) {
                        ActionButton(title: running ? "Pause" : "Run Raid", icon: running ? "pause.fill" : "timer") {
                            running.toggle()
                        }
                        ActionButton(title: "Reset", icon: "arrow.clockwise") {
                            running = false
                            store.raidSeconds = 24
                            ringProgress = 1
                        }
                    }
                }
            }

            PremiumCard {
                VStack(spacing: 14) {
                    SectionHeader(title: "Quick Events", action: nil)
                    Picker("Scoring Team", selection: $scoringTeam) {
                        Text(store.teamA).tag(store.teamA)
                        Text(store.teamB).tag(store.teamB)
                    }
                    .pickerStyle(.segmented)
                    .onAppear {
                        if scoringTeam.isEmpty {
                            scoringTeam = store.teamA
                        }
                    }
                    .onChange(of: store.teamA) { _, newValue in
                        if scoringTeam.isEmpty {
                            scoringTeam = newValue
                        }
                    }

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        GlowEventButton(title: "Raid Point", points: "+1") { store.addEvent("Raid Point", points: 1, team: scoringTarget) }
                        GlowEventButton(title: "Bonus", points: "+1") { store.addEvent("Bonus Point", points: 1, team: scoringTarget) }
                        GlowEventButton(title: "Super Raid", points: "+1") { store.addEvent("Super Raid", points: 1, team: scoringTarget) }
                        GlowEventButton(title: "All Out", points: "+2") { store.addEvent("All Out", points: 2, team: scoringTarget) }
                        GlowEventButton(title: "Revival", points: "R") { store.addEvent("Revival", points: 0, team: scoringTarget) }
                    }
                }
            }

            PremiumCard {
                VStack(alignment: .leading, spacing: 14) {
                    SectionHeader(title: "Match Timeline", action: "\(store.timeline.count) events")
                    ForEach(store.timeline) { event in
                        HStack {
                            Text(event.time)
                                .font(.system(size: 13, weight: .black, design: .rounded))
                                .foregroundStyle(Color.ixElectric)
                                .frame(width: 52, alignment: .leading)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(event.title)
                                    .font(.system(size: 15, weight: .heavy))
                                    .foregroundStyle(Color.ixNavy)
                                Text(event.team)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if event.points > 0 {
                                Text("+\(event.points)")
                                    .font(.system(size: 15, weight: .black))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color.ixElectric)
                                    .clipShape(Capsule())
                            }
                        }
                        Divider()
                    }
                }
            }
        }
    }

    private var scoringTarget: String {
        scoringTeam.isEmpty ? store.teamA : scoringTeam
    }
}

private struct ScoreTeam: View {
    let name: String
    let score: Int
    let alignment: HorizontalAlignment

    var body: some View {
        VStack(alignment: alignment, spacing: 8) {
            Text(name)
                .font(.system(size: 16, weight: .heavy))
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
            Text("\(score)")
                .font(.system(size: 54, weight: .black, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: alignment == .leading ? .leading : .trailing)
    }
}
