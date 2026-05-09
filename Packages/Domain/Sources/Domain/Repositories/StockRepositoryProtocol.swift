public protocol StockRepositoryProtocol: AnyObject {
    func fetchMarketSummary() async throws -> [Stock]
    func fetchStockDetail(symbol: String) async throws -> StockDetail
}
