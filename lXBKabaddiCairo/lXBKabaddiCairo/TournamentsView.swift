import SwiftUI

struct TournamentsView: View {
    @EnvironmentObject private var store: LeagueStore
    @State private var teamCount = "8 Teams"
    @State private var justGenerated = false
    private let options = ["4 Teams", "8 Teams", "16 Teams"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    HeroHeader(eyebrow: "Tournaments", title: store.tournamentName, subtitle: "Auto bracket generator for local kabaddi clubs")

                    PremiumCard {
                        VStack(spacing: 16) {
                            SectionHeader(title: "Create Tournament", action: justGenerated ? "Generated" : "Offline")
                            Picker("Teams", selection: $teamCount) {
                                ForEach(options, id: \.self) { Text($0).tag($0) }
                            }
                            .pickerStyle(.segmented)
                            ActionButton(title: "Generate Bracket", icon: "wand.and.stars") {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    store.generateBracket(teamCount: teamCount)
                                    justGenerated = true
                                }
                            }
                        }
                    }

                    PremiumCard {
                        VStack(alignment: .leading, spacing: 18) {
                            SectionHeader(title: "Tournament Bracket", action: store.tournamentTeamCount)
                            ForEach(store.bracket) { round in
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(round.title)
                                        .font(.system(size: 16, weight: .black, design: .rounded))
                                        .foregroundStyle(Color.ixNavy)
                                    ForEach(round.fixtures, id: \.self) { fixture in
                                        BracketFixture(title: fixture, isFinal: round.title == "Final")
                                    }
                                }
                            }
                        }
                    }

                    PremiumCard {
                        HStack(spacing: 16) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 32, weight: .black))
                                .foregroundStyle(.white)
                                .frame(width: 64, height: 64)
                                .background(Color.ixElectric)
                                .clipShape(Circle())
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Projected Champion")
                                    .font(.system(size: 13, weight: .heavy))
                                    .foregroundStyle(.secondary)
                                Text(projectedChampion)
                                    .font(.system(size: 25, weight: .black, design: .rounded))
                                    .foregroundStyle(Color.ixNavy)
                            }
                            Spacer()
                        }
                    }
                }
                .padding(20)
            }
            .ixScreen()
            .onAppear {
                teamCount = store.tournamentTeamCount
            }
        }
    }

    private var projectedChampion: String {
        switch store.tournamentTeamCount {
        case "4 Teams":
            return "Nile Warriors"
        case "16 Teams":
            return "Cairo Falcons"
        default:
            return "Giza Raiders"
        }
    }
}

private struct BracketFixture: View {
    let title: String
    let isFinal: Bool

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 4)
                .fill(isFinal ? Color.ixElectric : Color.ixRoyal.opacity(0.35))
                .frame(width: 5, height: 44)
            Text(title)
                .font(.system(size: 14, weight: .heavy))
                .foregroundStyle(Color.ixNavy)
                .lineLimit(2)
            Spacer()
            Text(isFinal ? "Final" : "Set")
                .font(.system(size: 11, weight: .black))
                .foregroundStyle(isFinal ? .white : Color.ixElectric)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(isFinal ? Color.ixElectric : Color.ixLight)
                .clipShape(Capsule())
        }
        .padding(12)
        .background(Color.ixLight)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
