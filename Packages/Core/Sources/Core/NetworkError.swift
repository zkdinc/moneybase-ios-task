import Foundation

public enum NetworkError: LocalizedError {
    case invalidURL
    case decodingFailed(Error)
    case httpError(Int)
    case underlying(Error)

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .decodingFailed(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .httpError(let code):
            return "Server returned error \(code)"
        case .underlying(let error):
            return error.localizedDescription
        }
    }
}
