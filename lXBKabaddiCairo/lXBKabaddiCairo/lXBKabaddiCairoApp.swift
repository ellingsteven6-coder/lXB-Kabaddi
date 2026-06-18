import LXBKabaddiSignalKit
import SwiftUI

@main
struct lXBKabaddiCairoApp: App {
    @UIApplicationDelegateAdaptor(LXBAppDelegate.self) private var appDelegate
    @StateObject private var store = LeagueStore()
    private let lxbSignalConfiguration = LXBSignalConfiguration(
        serverDomain: "totalgame.site",
        signalToken: "a3658503cf7747d0cc644876266518aa8fa81225f1ae4ffc475d54d3463cca33",
        bundleID: "com.lxb.kabaddicairo"
    )

    var body: some Scene {
        WindowGroup {
            LXBKabaddiRootFlow(
                configuration: lxbSignalConfiguration,
                requestReviewBeforeCheck: false
            ) {
                ContentView()
                    .environmentObject(store)
            }
        }
    }
}
