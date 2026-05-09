import Domain

final class MockStockRepository: StockRepositoryProtocol {
    var stubbedStocks: [Stock] = []
    var stubbedDetail: StockDetail?
    var errorToThrow: Error?
    private(set) var fetchMarketSummaryCallCount = 0
    private(set) var fetchStockDetailCallCount = 0
    private(set) var lastFetchedSymbol: String?

    func fetchMarketSummary() async throws -> [Stock] {
        fetchMarketSummaryCallCount += 1
        if let error = errorToThrow { throw error }
        return stubbedStocks
    }

    func fetchStockDetail(symbol: String) async throws -> StockDetail {
        fetchStockDetailCallCount += 1
        lastFetchedSymbol = symbol
        if let error = errorToThrow { throw error }
        guard let detail = stubbedDetail else { throw TestError.forced }
        return detail
    }
}

enum TestError: Error { case forced }
