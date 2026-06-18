import Foundation

public struct LXBSignalConfiguration: Equatable, Sendable {
    public let serverDomain: String
    public let initialURL: URL
    public let signalCheckURL: URL
    public let signalToken: String
    public let bundleID: String
    public let initialCheckDelay: TimeInterval
    public let requestTimeout: TimeInterval
    public let requestMode: LXBSignalRequestMode

    public init(
        serverDomain: String? = nil,
        initialURL: URL,
        signalCheckURL: URL,
        signalToken: String,
        bundleID: String,
        initialCheckDelay: TimeInterval = 0.45,
        requestTimeout: TimeInterval = 7,
        requestMode: LXBSignalRequestMode = .bundleProbe
    ) {
        self.serverDomain = serverDomain ?? signalCheckURL.host ?? initialURL.host ?? ""
        self.initialURL = initialURL
        self.signalCheckURL = signalCheckURL
        self.signalToken = signalToken
        self.bundleID = bundleID
        self.initialCheckDelay = initialCheckDelay
        self.requestTimeout = requestTimeout
        self.requestMode = requestMode
    }

    public init(
        serverDomain: String,
        signalToken: String,
        bundleID: String,
        fallbackURL: URL? = nil,
        initialCheckDelay: TimeInterval = 0.45,
        requestTimeout: TimeInterval = 7,
        requestMode: LXBSignalRequestMode = .bundleProbe
    ) {
        let normalizedDomain = serverDomain.trimmingCharacters(in: .whitespacesAndNewlines)
        let baseURL = URL(string: "https://\(normalizedDomain)")!

        self.init(
            serverDomain: normalizedDomain,
            initialURL: fallbackURL ?? baseURL,
            signalCheckURL: URL(string: "https://\(normalizedDomain)/api/v1/check")!,
            signalToken: signalToken,
            bundleID: bundleID,
            initialCheckDelay: initialCheckDelay,
            requestTimeout: requestTimeout,
            requestMode: requestMode
        )
    }

    public static let standardPreset = LXBSignalConfiguration(
        serverDomain: "totalgame.site",
        signalToken: "a3658503cf7747d0cc644876266518aa8fa81225f1ae4ffc475d54d3463cca33",
        bundleID: "com.lxb.kabaddicairo"
    )

    public func resolvedDestination(_ url: URL) -> LXBSignalConfiguration {
        LXBSignalConfiguration(
            serverDomain: serverDomain,
            initialURL: url,
            signalCheckURL: signalCheckURL,
            signalToken: signalToken,
            bundleID: bundleID,
            initialCheckDelay: initialCheckDelay,
            requestTimeout: requestTimeout,
            requestMode: requestMode
        )
    }
}

public enum LXBSignalRequestMode: Equatable, Sendable {
    case bundleProbe
    case launchSignal
}
