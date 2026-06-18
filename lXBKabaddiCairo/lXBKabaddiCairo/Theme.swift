import SwiftUI

extension Color {
    static let ixRoyal = Color(red: 15 / 255, green: 45 / 255, blue: 104 / 255)
    static let ixElectric = Color(red: 31 / 255, green: 140 / 255, blue: 255 / 255)
    static let ixLight = Color(red: 238 / 255, green: 243 / 255, blue: 248 / 255)
    static let ixNavy = Color(red: 9 / 255, green: 26 / 255, blue: 58 / 255)
    static let ixInk = Color(red: 20 / 255, green: 31 / 255, blue: 52 / 255)
}

struct IXTheme {
    static let blueGradient = LinearGradient(
        colors: [.ixNavy, .ixRoyal, .ixElectric],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let lightGradient = LinearGradient(
        colors: [.white, .ixLight],
        startPoint: .top,
        endPoint: .bottom
    )
}

struct ScreenBackground: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            Color.ixLight.ignoresSafeArea()
            content
        }
    }
}

extension View {
    func ixScreen() -> some View {
        modifier(ScreenBackground())
    }
}
