import Foundation
@testable import Data

final class MockRemoteStockDataSource: RemoteStockDataSourceProtocol {
    var stubbedMarketSummary: MarketSummaryDTO?
    var stubbedStockDetail: StockDetailDTO?
    var shouldThrow = false
    private(set) var fetchMarketSummaryCallCount = 0
    private(set) var fetchStockDetailCallCount = 0

    func fetchMarketSummary() async throws -> MarketSummaryDTO {
        fetchMarketSummaryCallCount += 1
        if shouldThrow { throw DataTestError.forced }
        return stubbedMarketSummary ?? MarketSummaryDTO(
            marketSummaryAndSparkResponse: .init(result: [], error: nil)
        )
    }

    func fetchStockDetail(symbol: String) async throws -> StockDetailDTO {
        fetchStockDetailCallCount += 1
        if shouldThrow { throw DataTestError.forced }
        return stubbedStockDetail ?? StockDetailDTO(quoteResponse: .init(result: []))
    }
}

enum DataTestError: Error { case forced }
