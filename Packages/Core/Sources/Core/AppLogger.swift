public enum AppLogger {

    public enum LogType {
        case info
        case debug
        case warning
        case error
        case network

        var symbol: String {
            switch self {
            case .info:    return "ℹ️"
            case .debug:   return "🔍"
            case .warning: return "⚠️"
            case .error:   return "❌"
            case .network: return "🌐"
            }
        }
    }

    public static func log(_ message: String, type: LogType = .debug) {
        #if DEBUG
        print("\(type.symbol) \(message)")
        #endif
    }
}
