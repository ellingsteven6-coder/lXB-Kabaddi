import Foundation
import SwiftUI

struct Club: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let city: String
    let points: Int
    let wins: Int
    let color: Color
    let mark: String
}

struct Player: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let role: String
    let club: String
    let matches: Int
    let raidPoints: Int
    let tacklePoints: Int
    let successRate: Int
    let attack: Int
    let defense: Int
    let stamina: Int
    let initials: String
}

struct MatchEvent: Identifiable, Hashable {
    let id = UUID()
    let time: String
    let title: String
    let team: String
    let points: Int
}

struct TournamentRound: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let fixtures: [String]
}

struct AcademyArticle: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let symbol: String
    let bullets: [String]
}

final class LeagueStore: ObservableObject {
    @Published var teamA = "Cairo Falcons"
    @Published var teamB = "Nile Warriors"
    @Published var matchFormat = "League"
    @Published var scoreA = 24
    @Published var scoreB = 21
    @Published var raidSeconds = 24
    @Published var tournamentName = "Cairo Summer Cup"
    @Published var tournamentTeamCount = "8 Teams"
    @Published var generatedBracket: [TournamentRound] = []
    @Published var timeline: [MatchEvent] = [
        .init(time: "04:12", title: "Super Raid", team: "Cairo Falcons", points: 3),
        .init(time: "07:55", title: "Bonus Point", team: "Nile Warriors", points: 1),
        .init(time: "10:20", title: "All Out", team: "Cairo Falcons", points: 2)
    ]
    @Published var recentActivities: [String] = [
        "Match saved - Falcons 24 - 21 Warriors",
        "Tournament updated - Cairo Summer Cup bracket generated",
        "New player added - Ahmed Hassan joined Cairo Falcons"
    ]

    let clubs: [Club] = [
        .init(name: "Cairo Falcons", city: "Cairo", points: 128, wins: 14, color: .ixElectric, mark: "bolt.fill"),
        .init(name: "Nile Warriors", city: "Giza", points: 121, wins: 13, color: .ixRoyal, mark: "shield.fill"),
        .init(name: "Giza Raiders", city: "Giza", points: 117, wins: 12, color: .ixNavy, mark: "figure.run"),
        .init(name: "Alexandria Tigers", city: "Alexandria", points: 109, wins: 10, color: .orange, mark: "flame.fill"),
        .init(name: "Luxor Kings", city: "Luxor", points: 98, wins: 9, color: .purple, mark: "crown.fill")
    ]

    @Published var players: [Player] = [
        .init(name: "Ahmed Hassan", role: "Raider", club: "Cairo Falcons", matches: 31, raidPoints: 214, tacklePoints: 87, successRate: 72, attack: 78, defense: 84, stamina: 88, initials: "AH"),
        .init(name: "Omar Selim", role: "All-rounder", club: "Nile Warriors", matches: 28, raidPoints: 176, tacklePoints: 101, successRate: 69, attack: 82, defense: 77, stamina: 86, initials: "OS"),
        .init(name: "Youssef Nabil", role: "Defender", club: "Giza Raiders", matches: 35, raidPoints: 92, tacklePoints: 142, successRate: 75, attack: 62, defense: 91, stamina: 80, initials: "YN"),
        .init(name: "Karim Adel", role: "Raider", club: "Alexandria Tigers", matches: 24, raidPoints: 188, tacklePoints: 54, successRate: 71, attack: 87, defense: 58, stamina: 83, initials: "KA")
    ]

    let academy: [AcademyArticle] = [
        .init(title: "Rules of Kabaddi", subtitle: "Core scoring, raid limits, lobby zones", symbol: "book.closed.fill", bullets: ["One raider crosses the midline", "A raid lasts 30 seconds", "Touch defenders and return safely"]),
        .init(title: "Raid Basics", subtitle: "Footwork, breath rhythm, safe exits", symbol: "figure.run.circle.fill", bullets: ["Attack open corners", "Read the chain before commitment", "Exit before the trap closes"]),
        .init(title: "Defense Systems", subtitle: "Corners, covers, chain tackles", symbol: "shield.lefthalf.filled", bullets: ["Keep compact spacing", "Force raider wide", "Commit together on contact"]),
        .init(title: "Match Signals", subtitle: "Referee calls and table signals", symbol: "hand.raised.fill", bullets: ["Bonus line signal", "All Out reset", "Do-or-Die raid call"]),
        .init(title: "Referee Guide", subtitle: "Local tournament operating flow", symbol: "whistle.fill", bullets: ["Confirm roster before start", "Log every event", "Announce revival clearly"])
    ]

    var bracket: [TournamentRound] {
        generatedBracket.isEmpty ? makeBracket(teamCount: tournamentTeamCount) : generatedBracket
    }

    func addEvent(_ title: String, points: Int, team: String? = nil) {
        let target = team ?? teamA
        if target == teamA {
            scoreA += points
        } else {
            scoreB += points
        }
        timeline.insert(.init(time: currentClockStamp(), title: title, team: target, points: points), at: 0)
        recordActivity("\(title) - \(target)")
        LXBFirebase.logEvent("lxb_match_event", parameters: [
            "event": title,
            "team": target,
            "points": points
        ])
    }

    func startMatch() {
        scoreA = 0
        scoreB = 0
        raidSeconds = 24
        timeline.insert(.init(time: "00:00", title: "\(matchFormat) Started", team: "\(teamA) vs \(teamB)", points: 0), at: 0)
        recordActivity("Match started - \(teamA) vs \(teamB)")
        LXBFirebase.logEvent("lxb_start_match", parameters: [
            "team_a": teamA,
            "team_b": teamB,
            "format": matchFormat
        ])
    }

    func resetRaidTimer() {
        raidSeconds = 24
        recordActivity("Raid timer reset - 24 seconds ready")
    }

    func addPlayer(name: String, role: String, club: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        let player = Player(
            name: trimmedName,
            role: role,
            club: club,
            matches: 0,
            raidPoints: 0,
            tacklePoints: 0,
            successRate: 0,
            attack: Int.random(in: 58...86),
            defense: Int.random(in: 56...88),
            stamina: Int.random(in: 64...92),
            initials: initials(for: trimmedName)
        )
        players.insert(player, at: 0)
        recordActivity("New player added - \(trimmedName) joined \(club)")
        LXBFirebase.logEvent("lxb_add_player", parameters: [
            "role": role,
            "club": club
        ])
    }

    func createTournament(name: String, teamCount: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        tournamentName = trimmedName.isEmpty ? "Cairo Local Cup" : trimmedName
        tournamentTeamCount = teamCount
        generatedBracket = makeBracket(teamCount: teamCount)
        recordActivity("Tournament created - \(tournamentName) with \(teamCount)")
        LXBFirebase.logEvent("lxb_create_tournament", parameters: [
            "name": tournamentName,
            "team_count": teamCount
        ])
    }

    func generateBracket(teamCount: String) {
        tournamentTeamCount = teamCount
        generatedBracket = makeBracket(teamCount: teamCount)
        recordActivity("Bracket generated - \(tournamentTeamCount) for \(tournamentName)")
        LXBFirebase.logEvent("lxb_generate_bracket", parameters: [
            "name": tournamentName,
            "team_count": teamCount,
            "rounds": generatedBracket.count
        ])
    }

    private func recordActivity(_ activity: String) {
        recentActivities.insert(activity, at: 0)
        recentActivities = Array(recentActivities.prefix(6))
    }

    private func currentClockStamp() -> String {
        let minute = Int.random(in: 1...39)
        let second = Int.random(in: 0...59)
        return String(format: "%02d:%02d", minute, second)
    }

    private func initials(for name: String) -> String {
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).compactMap(\.first)
        return String(letters).uppercased()
    }

    private func makeBracket(teamCount: String) -> [TournamentRound] {
        switch teamCount {
        case "4 Teams":
            return [
                .init(title: "Semi Finals", fixtures: ["Cairo Falcons vs Luxor Kings", "Nile Warriors vs Giza Raiders"]),
                .init(title: "Final", fixtures: ["Winner SF1 vs Winner SF2"])
            ]
        case "16 Teams":
            return [
                .init(title: "Round of 16", fixtures: [
                    "Cairo Falcons vs Aswan Suns",
                    "Nile Warriors vs Delta Storm",
                    "Giza Raiders vs Sinai Hawks",
                    "Alexandria Tigers vs Luxor Kings",
                    "Port Said Sharks vs Maadi Lions",
                    "Suez Chargers vs Mansoura Knights",
                    "Heliopolis Comets vs Fayoum Foxes",
                    "New Cairo Titans vs Dokki Wolves"
                ]),
                .init(title: "Quarter Finals", fixtures: ["Winner R16-1 vs Winner R16-2", "Winner R16-3 vs Winner R16-4", "Winner R16-5 vs Winner R16-6", "Winner R16-7 vs Winner R16-8"]),
                .init(title: "Semi Finals", fixtures: ["Winner QF1 vs Winner QF2", "Winner QF3 vs Winner QF4"]),
                .init(title: "Final", fixtures: ["Winner SF1 vs Winner SF2"])
            ]
        default:
            return [
                .init(title: "Quarter Finals", fixtures: ["Cairo Falcons vs Luxor Kings", "Nile Warriors vs Delta Storm", "Giza Raiders vs Sinai Hawks", "Alexandria Tigers vs Aswan Suns"]),
                .init(title: "Semi Finals", fixtures: ["Winner QF1 vs Winner QF2", "Winner QF3 vs Winner QF4"]),
                .init(title: "Final", fixtures: ["Winner SF1 vs Winner SF2"])
            ]
        }
    }
}
