import Foundation

public enum APIConfig {
    public private(set) static var rapidAPIKey = ""
    public private(set) static var rapidAPIHost = ""
    public static var baseURL: String { "https://\(rapidAPIHost)" }

    public static func configure(apiKey: String, apiHost: String) {
        rapidAPIKey = apiKey
        rapidAPIHost = apiHost
    }
}
