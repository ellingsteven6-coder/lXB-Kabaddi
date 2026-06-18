import SwiftUI

#if canImport(UIKit)
import UIKit

private struct LXBAudioActivationModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .onAppear {
                LXBGameRuntime.activateGameAudio()
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                LXBGameRuntime.activateGameAudio()
            }
    }
}

extension View {
    func lxbKeepsAudioAlive() -> some View {
        modifier(LXBAudioActivationModifier())
    }
}
#endif
