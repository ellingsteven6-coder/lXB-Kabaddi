import SwiftUI

struct PlayersView: View {
    @EnvironmentObject private var store: LeagueStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    HeroHeader(eyebrow: "Players", title: "Athlete Index", subtitle: "Raiders, defenders and all-rounders in one local catalog")

                    ForEach(store.players) { player in
                        NavigationLink {
                            PlayerProfileView(player: player)
                        } label: {
                            PlayerCard(player: player)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
            .ixScreen()
        }
    }
}

private struct PlayerCard: View {
    let player: Player

    var body: some View {
        PremiumCard {
            HStack(spacing: 16) {
                Avatar(initials: player.initials, size: 74)
                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(player.name)
                                .font(.system(size: 19, weight: .black, design: .rounded))
                                .foregroundStyle(Color.ixNavy)
                            Text("\(player.role) - \(player.club)")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .black))
                            .foregroundStyle(Color.ixElectric)
                    }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        StatPill(title: "Matches", value: "\(player.matches)")
                        StatPill(title: "Raid", value: "\(player.raidPoints)")
                        StatPill(title: "Tackle", value: "\(player.tacklePoints)")
                        StatPill(title: "Success", value: "\(player.successRate)%")
                    }
                }
            }
        }
    }
}

struct PlayerProfileView: View {
    let player: Player

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                VStack(spacing: 16) {
                    Avatar(initials: player.initials, size: 118)
                    VStack(spacing: 4) {
                        Text(player.name)
                            .font(.system(size: 32, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                        Text("\(player.role) - \(player.club)")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white.opacity(0.75))
                    }
                    HStack(spacing: 10) {
                        StatChip(title: "Attack", value: player.attack)
                        StatChip(title: "Defense", value: player.defense)
                        StatChip(title: "Stamina", value: player.stamina)
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(IXTheme.blueGradient)
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))

                PremiumCard {
                    VStack(spacing: 18) {
                        SectionHeader(title: "Performance Radar", action: "FIFA style")
                        RadarChart(values: [
                            Double(player.attack),
                            Double(player.defense),
                            Double(player.stamina),
                            Double(player.successRate),
                            Double(min(100, player.raidPoints / 3))
                        ], labels: ["Attack", "Defense", "Stamina", "Success", "Raid IQ"])
                        .frame(height: 250)
                    }
                }

                PremiumCard {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: "Match History", action: nil)
                        HistoryRow(result: "W", match: "Cairo Falcons vs Nile Warriors", detail: "18 raid points - 4 tackles")
                        HistoryRow(result: "W", match: "Cairo Falcons vs Giza Raiders", detail: "11 raid points - Super Raid")
                        HistoryRow(result: "L", match: "Cairo Falcons vs Alexandria Tigers", detail: "9 raid points - 2 bonus")
                    }
                }
            }
            .padding(20)
        }
        .ixScreen()
        .navigationTitle("Player Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct Avatar: View {
    let initials: String
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [.ixElectric, .ixRoyal], startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle()
                .stroke(.white.opacity(0.42), lineWidth: 3)
            Text(initials)
                .font(.system(size: size * 0.32, weight: .black, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .shadow(color: .ixElectric.opacity(0.3), radius: 16, x: 0, y: 8)
    }
}

private struct StatChip: View {
    let title: String
    let value: Int

    var body: some View {
        VStack(spacing: 3) {
            Text("\(value)")
                .font(.system(size: 24, weight: .black, design: .rounded))
            Text(title)
                .font(.system(size: 11, weight: .heavy))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.white.opacity(0.13))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct RadarChart: View {
    let values: [Double]
    let labels: [String]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                RadarGrid(sides: values.count, size: geo.size)
                RadarPolygon(values: values, size: geo.size)
                RadarLabels(labels: labels, size: geo.size)
            }
        }
    }
}

private struct RadarGrid: View {
    let sides: Int
    let size: CGSize

    private var chartSize: CGFloat { min(size.width, size.height) * 0.76 }
    private var center: CGPoint { CGPoint(x: size.width / 2, y: size.height / 2) }

    var body: some View {
        ZStack {
            ForEach(1...4, id: \.self) { ring in
                PolygonShape(sides: sides, scale: CGFloat(ring) / 4)
                    .stroke(Color.ixRoyal.opacity(0.14), lineWidth: 1)
                    .frame(width: chartSize, height: chartSize)
                    .position(center)
            }
        }
    }
}

private struct RadarPolygon: View {
    let values: [Double]
    let size: CGSize

    private var chartSize: CGFloat { min(size.width, size.height) * 0.76 }
    private var center: CGPoint { CGPoint(x: size.width / 2, y: size.height / 2) }

    var body: some View {
        ZStack {
            PolygonDataShape(values: values)
                .fill(Color.ixElectric.opacity(0.28))
            PolygonDataShape(values: values)
                .stroke(Color.ixElectric, lineWidth: 3)
        }
        .frame(width: chartSize, height: chartSize)
        .position(center)
    }
}

private struct RadarLabels: View {
    let labels: [String]
    let size: CGSize

    private var center: CGPoint { CGPoint(x: size.width / 2, y: size.height / 2) }
    private var radius: CGFloat { min(size.width, size.height) * 0.46 }

    var body: some View {
        ZStack {
            ForEach(labels.indices, id: \.self) { index in
                Text(labels[index])
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundStyle(Color.ixNavy)
                    .position(labelPoint(index: index))
            }
        }
    }

    private func labelPoint(index: Int) -> CGPoint {
        let angle = CGFloat((Double(index) / Double(labels.count)) * 2 * .pi - .pi / 2)
        return CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
    }
}

private struct PolygonShape: Shape {
    let sides: Int
    let scale: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2 * scale
        for index in 0..<sides {
            let angle = CGFloat((Double(index) / Double(sides)) * 2 * .pi - .pi / 2)
            let point = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            index == 0 ? path.move(to: point) : path.addLine(to: point)
        }
        path.closeSubpath()
        return path
    }
}

private struct PolygonDataShape: Shape {
    let values: [Double]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        for index in values.indices {
            let angle = CGFloat((Double(index) / Double(values.count)) * 2 * .pi - .pi / 2)
            let scaled = CGFloat(max(0, min(values[index], 100)) / 100)
            let point = CGPoint(x: center.x + cos(angle) * radius * scaled, y: center.y + sin(angle) * radius * scaled)
            index == 0 ? path.move(to: point) : path.addLine(to: point)
        }
        path.closeSubpath()
        return path
    }
}

private struct HistoryRow: View {
    let result: String
    let match: String
    let detail: String

    var body: some View {
        HStack(spacing: 12) {
            Text(result)
                .font(.system(size: 14, weight: .black))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(result == "W" ? Color.ixElectric : Color.red)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(match).font(.system(size: 15, weight: .heavy)).foregroundStyle(Color.ixNavy)
                Text(detail).font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary)
            }
            Spacer()
        }
    }
}
