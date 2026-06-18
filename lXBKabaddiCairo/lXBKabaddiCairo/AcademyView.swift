import SwiftUI

struct AcademyView: View {
    @EnvironmentObject private var store: LeagueStore
    @State private var selectedAnswer: String?
    private let answers = ["Fast bonus touch", "Deep lobby escape", "Force chain tackle"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    HeroHeader(eyebrow: "Academy", title: "Train Smarter", subtitle: "Rules, referee guide and tactical raid scenarios")

                    PremiumCard {
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Smart Raid Trainer", action: "Scenario")
                            HStack(alignment: .center, spacing: 16) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .fill(IXTheme.blueGradient)
                                    VStack(spacing: 8) {
                                        Text("3")
                                            .font(.system(size: 48, weight: .black, design: .rounded))
                                        Text("defenders left")
                                            .font(.system(size: 12, weight: .heavy))
                                    }
                                    .foregroundStyle(.white)
                                }
                                .frame(width: 116, height: 132)

                                VStack(alignment: .leading, spacing: 9) {
                                    Text("20 sec")
                                        .font(.system(size: 28, weight: .black, design: .rounded))
                                        .foregroundStyle(Color.ixNavy)
                                    Text("What is the best action against a compact right-corner chain?")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            ForEach(answers, id: \.self) { answer in
                                Button {
                                    withAnimation(.spring(response: 0.28, dampingFraction: 0.75)) {
                                        selectedAnswer = answer
                                    }
                                } label: {
                                    HStack {
                                        Text(answer)
                                            .font(.system(size: 14, weight: .heavy))
                                        Spacer()
                                        if selectedAnswer == answer {
                                            Image(systemName: answer == "Fast bonus touch" ? "checkmark.circle.fill" : "xmark.circle.fill")
                                        }
                                    }
                                    .foregroundStyle(selectedAnswer == answer ? .white : Color.ixNavy)
                                    .padding(14)
                                    .background(selectedAnswer == answer ? Color.ixElectric : Color.ixLight)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    PremiumCard {
                        VStack(alignment: .leading, spacing: 18) {
                            SectionHeader(title: "Kabaddi Library", action: "\(store.academy.count) guides")
                            ForEach(store.academy) { article in
                                NavigationLink {
                                    AcademyArticleView(article: article)
                                } label: {
                                    ArticleRow(article: article)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    PremiumCard {
                        VStack(alignment: .leading, spacing: 14) {
                            SectionHeader(title: "Kabaddi Glossary", action: nil)
                            GlossaryTerm(term: "Raid", definition: "An attacking run into the opponent half while chanting kabaddi.")
                            GlossaryTerm(term: "Bonus Line", definition: "A scoring line used when enough defenders are active.")
                            GlossaryTerm(term: "All Out", definition: "A full team elimination that awards extra points and resets players.")
                            GlossaryTerm(term: "Do-or-Die Raid", definition: "A pressure raid after consecutive empty raids.")
                        }
                    }

                    PremiumCard {
                        VStack(alignment: .leading, spacing: 14) {
                            SectionHeader(title: "Club Collection", action: "Egypt")
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                ForEach(store.clubs) { club in
                                    VStack(spacing: 10) {
                                        Image(systemName: club.mark)
                                            .font(.system(size: 24, weight: .black))
                                            .foregroundStyle(.white)
                                            .frame(width: 52, height: 52)
                                            .background(club.color)
                                            .clipShape(Circle())
                                        Text(club.name)
                                            .font(.system(size: 13, weight: .black))
                                            .foregroundStyle(Color.ixNavy)
                                            .multilineTextAlignment(.center)
                                            .lineLimit(2)
                                    }
                                    .frame(maxWidth: .infinity, minHeight: 120)
                                    .background(Color.ixLight)
                                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .ixScreen()
        }
    }
}

private struct ArticleRow: View {
    let article: AcademyArticle

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: article.symbol)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(IXTheme.blueGradient)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(article.title)
                    .font(.system(size: 15, weight: .black))
                    .foregroundStyle(Color.ixNavy)
                Text(article.subtitle)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .black))
                .foregroundStyle(Color.ixElectric)
        }
    }
}

struct AcademyArticleView: View {
    let article: AcademyArticle

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                VStack(spacing: 16) {
                    Image(systemName: article.symbol)
                        .font(.system(size: 48, weight: .black))
                        .foregroundStyle(.white)
                    Text(article.title)
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                    Text(article.subtitle)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(26)
                .background(IXTheme.blueGradient)
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))

                PremiumCard {
                    VStack(spacing: 12) {
                        SectionHeader(title: "Field Scheme", action: nil)
                        FieldDiagram()
                            .frame(height: 210)
                    }
                }

                PremiumCard {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: "Key Points", action: nil)
                        ForEach(article.bullets, id: \.self) { bullet in
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.ixElectric)
                                Text(bullet)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(Color.ixNavy)
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
        .ixScreen()
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct FieldDiagram: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.ixRoyal)
                Rectangle()
                    .fill(.white.opacity(0.8))
                    .frame(width: 3)
                RoundedRectangle(cornerRadius: 2)
                    .stroke(.white.opacity(0.75), lineWidth: 2)
                    .frame(width: w * 0.78, height: h * 0.65)
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color.ixElectric)
                        .frame(width: 20, height: 20)
                        .position(x: w * 0.72, y: h * (0.34 + Double(index) * 0.16))
                }
                Circle()
                    .fill(.white)
                    .frame(width: 24, height: 24)
                    .position(x: w * 0.28, y: h * 0.5)
                Text("BONUS LINE")
                    .font(.system(size: 10, weight: .black))
                    .foregroundStyle(.white.opacity(0.7))
                    .position(x: w * 0.5, y: h * 0.22)
            }
        }
    }
}

private struct GlossaryTerm: View {
    let term: String
    let definition: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(term)
                .font(.system(size: 15, weight: .black))
                .foregroundStyle(Color.ixNavy)
            Text(definition)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.ixLight)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
