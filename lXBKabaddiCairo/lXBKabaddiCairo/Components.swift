import SwiftUI

struct PremiumCard<Content: View>: View {
    let padding: CGFloat
    @ViewBuilder var content: Content

    init(padding: CGFloat = 18, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: .ixRoyal.opacity(0.08), radius: 22, x: 0, y: 12)
    }
}

struct SectionHeader: View {
    let title: String
    let action: String?

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundStyle(Color.ixNavy)
            Spacer()
            if let action {
                Text(action)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.ixElectric)
            }
        }
    }
}

struct HeroHeader: View {
    let eyebrow: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 7) {
                    Text(eyebrow.uppercased())
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundStyle(.white.opacity(0.72))
                    Text(title)
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.78))
                }
                Spacer()
                ZStack {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(.white.opacity(0.14))
                        .frame(width: 78, height: 78)
                    Image("BrandLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 70, height: 70)
                        .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 19, style: .continuous)
                                .stroke(.white.opacity(0.35), lineWidth: 1)
                        }
                }
            }
        }
        .padding(24)
        .background(IXTheme.blueGradient)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: .ixElectric.opacity(0.22), radius: 26, x: 0, y: 14)
    }
}

struct StatPill: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(Color.ixNavy)
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.ixLight)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .black))
                Text(title)
                    .font(.system(size: 15, weight: .black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(LinearGradient(colors: [.ixRoyal, .ixElectric], startPoint: .topLeading, endPoint: .bottomTrailing))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .ixElectric.opacity(0.25), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(.plain)
    }
}

struct GlowEventButton: View {
    let title: String
    let points: String
    let action: () -> Void
    @State private var flash = false

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.55)) {
                flash = true
                action()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                withAnimation(.easeOut(duration: 0.35)) { flash = false }
            }
        } label: {
            VStack(spacing: 5) {
                Text(points)
                    .font(.system(size: 18, weight: .black, design: .rounded))
                Text(title)
                    .font(.system(size: 12, weight: .heavy))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(flash ? .white : Color.ixNavy)
            .frame(maxWidth: .infinity, minHeight: 70)
            .background(flash ? Color.ixElectric : Color.ixLight)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: flash ? .ixElectric.opacity(0.45) : .clear, radius: 18, x: 0, y: 8)
        }
        .buttonStyle(.plain)
    }
}
