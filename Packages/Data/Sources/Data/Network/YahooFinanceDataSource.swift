import Foundation
import Core

final class YahooFinanceDataSource: RemoteStockDataSourceProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    private func makeRequest(for url: URL) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.get
        request.setValue(MIMEType.json,          forHTTPHeaderField: HTTPHeaderField.contentType)
        request.setValue(APIConfig.rapidAPIKey,  forHTTPHeaderField: HTTPHeaderField.rapidAPIKey)
        request.setValue(APIConfig.rapidAPIHost, forHTTPHeaderField: HTTPHeaderField.rapidAPIHost)
        return request
    }

    func fetchMarketSummary() async throws -> MarketSummaryDTO {
        guard let url = URL(string: "\(APIConfig.baseURL)\(Endpoint.marketSummary)?region=US") else {
            throw NetworkError.invalidURL
        }
        return try await fetch(MarketSummaryDTO.self, request: makeRequest(for: url))
    }

    func fetchStockDetail(symbol: String) async throws -> StockDetailDTO {
        guard let encoded = symbol.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(APIConfig.baseURL)\(Endpoint.quotes)?region=US&symbols=\(encoded)") else {
            throw NetworkError.invalidURL
        }
        return try await fetch(StockDetailDTO.self, request: makeRequest(for: url))
    }

    private func fetch<T: Decodable>(_ type: T.Type, request: URLRequest) async throws -> T {
        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw NetworkError.httpError(http.statusCode)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            AppLogger.log("Decode failed for \(T.self)", type: .warning)
            AppLogger.log("Error: \(error)", type: .error)
            if let raw = String(data: data, encoding: .utf8) {
                AppLogger.log("Raw response (first 1000 chars): \(raw.prefix(1000))", type: .network)
            }
            throw NetworkError.decodingFailed(error)
        }
    }
}

// MARK: - Constants

private enum HTTPMethod {
    static let get = "GET"
}

private enum MIMEType {
    static let json = "application/json"
}

private enum HTTPHeaderField {
    static let contentType = "Content-Type"
    static let rapidAPIKey = "x-rapidapi-key"
    static let rapidAPIHost = "x-rapidapi-host"
}

private enum Endpoint {
    static let marketSummary = "/market/v2/get-summary"
    static let quotes        = "/market/v2/get-quotes"
}
