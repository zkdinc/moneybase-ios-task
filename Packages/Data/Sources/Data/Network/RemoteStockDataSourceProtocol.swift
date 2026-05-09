protocol RemoteStockDataSourceProtocol: AnyObject {
    func fetchMarketSummary() async throws -> MarketSummaryDTO
    func fetchStockDetail(symbol: String) async throws -> StockDetailDTO
}
