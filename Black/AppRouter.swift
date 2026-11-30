import Foundation
#if DEBUG
import OSLog

let webGateLog = Logger(subsystem: Bundle.main.bundleIdentifier ?? "RidgeWard", category: "WebGate")
#endif

@MainActor

final class AppRouter {
    static let shared = AppRouter()

    private let networkService: NetworkService
    private let dataCache: DataCache

    private init() {
        self.networkService = NetworkService.shared
        self.dataCache = DataCache.shared
    }

    func determineInitialRoute(completion: @escaping (DisplayMode, String?) -> Void) {
        if dataCache.wasRegistrationAttempted {
            #if DEBUG
            webGateLog.info("Using cached route: \(self.dataCache.hasContentURL ? "web" : "native", privacy: .public)")
            #endif
            if dataCache.hasContentURL, let cachedURL = dataCache.contentURL {
                completion(.webContent, cachedURL)
            } else {
                completion(.nativeInterface, nil)
            }
            return
        }

        networkService.performRegistration { mode, url in
            completion(mode, url)
        }
    }
}
