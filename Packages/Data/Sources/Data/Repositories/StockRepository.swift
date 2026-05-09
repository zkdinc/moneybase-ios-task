import Foundation
import Domain
import Core

public final class StockRepository: StockRepositoryProtocol {
    private let dataSource: any RemoteStockDataSourceProtocol
    private let localDataSource: LocalStockDataSource

    init(dataSource: any RemoteStockDataSourceProtocol, localDataSource: LocalStockDataSource) {
        self.dataSource = dataSource
        self.localDataSource = localDataSource
    }

    public func fetchMarketSummary() async throws -> [Stock] {
        let cached = await localDataSource.fetchStocks()
        if !cached.isEmpty {
            Task { await refreshMarketSummary() }
            return cached
        }
        return try await fetchAndCacheMarketSummary()
    }

    public func fetchStockDetail(symbol: String) async throws -> StockDetail {
        if let cached = await localDataSource.fetchStockDetail(symbol: symbol) {
            Task { await refreshStockDetail(symbol: symbol) }
            return cached
        }
        return try await fetchAndCacheStockDetail(symbol: symbol)
    }

    private func fetchAndCacheMarketSummary() async throws -> [Stock] {
        let dto = try await dataSource.fetchMarketSummary()
        let stocks = (dto.marketSummaryAndSparkResponse.result ?? []).compactMap(StockMapper.map)
        await localDataSource.saveStocks(stocks)
        return stocks
    }

    private func fetchAndCacheStockDetail(symbol: String) async throws -> StockDetail {
        let dto = try await dataSource.fetchStockDetail(symbol: symbol)
        guard let detail = StockDetailMapper.map(dto) else {
            throw NetworkError.decodingFailed(
                NSError(domain: "StockRepository", code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Missing price data in response"])
            )
        }
        await localDataSource.saveStockDetail(detail)
        return detail
    }

    private func refreshMarketSummary() async {
        _ = try? await fetchAndCacheMarketSummary()
    }

    private func refreshStockDetail(symbol: String) async {
        _ = try? await fetchAndCacheStockDetail(symbol: symbol)
    }
}
