#if DEBUG
import Domain

// MARK: - Mock Use Cases

final class PreviewFetchMarketSummaryUseCase: FetchMarketSummaryUseCaseProtocol {
    private let result: Result<[Stock], Error>

    init(stocks: [Stock] = PreviewData.stocks) {
        self.result = .success(stocks)
    }

    init(error: Error) {
        self.result = .failure(error)
    }

    func execute() async throws -> [Stock] {
        switch result {
        case .success(let stocks): return stocks
        case .failure(let error):  throw error
        }
    }
}

final class PreviewFetchStockDetailUseCase: FetchStockDetailUseCaseProtocol {
    private let result: Result<StockDetail, Error>

    init(detail: StockDetail = PreviewData.detail()) {
        self.result = .success(detail)
    }

    init(error: Error) {
        self.result = .failure(error)
    }

    func execute(symbol: String) async throws -> StockDetail {
        switch result {
        case .success(let detail): return detail
        case .failure(let error):  throw error
        }
    }
}

// MARK: - Shared Preview Data

enum PreviewData {
    static let stocks: [Stock] = [
        Stock(id: "AAPL", symbol: "AAPL", shortName: "Apple Inc.",
              exchangeName: "NASDAQ", currency: "USD",
              regularMarketPrice: 189.84, priceFormatted: "189.84",
              regularMarketChange: 1.23, changeFormatted: "+1.23",
              regularMarketChangePercent: 0.65, changePercentFormatted: "+0.65%"),
        Stock(id: "TSLA", symbol: "TSLA", shortName: "Tesla Inc.",
              exchangeName: "NASDAQ", currency: "USD",
              regularMarketPrice: 245.67, priceFormatted: "245.67",
              regularMarketChange: -3.21, changeFormatted: "-3.21",
              regularMarketChangePercent: -1.29, changePercentFormatted: "-1.29%"),
        Stock(id: "MSFT", symbol: "MSFT", shortName: "Microsoft Corp.",
              exchangeName: "NASDAQ", currency: "USD",
              regularMarketPrice: 415.32, priceFormatted: "415.32",
              regularMarketChange: 0.87, changeFormatted: "+0.87",
              regularMarketChangePercent: 0.21, changePercentFormatted: "+0.21%"),
        Stock(id: "GOOGL", symbol: "GOOGL", shortName: "Alphabet Inc.",
              exchangeName: "NASDAQ", currency: "USD",
              regularMarketPrice: 172.50, priceFormatted: "172.50",
              regularMarketChange: 2.10, changeFormatted: "+2.10",
              regularMarketChangePercent: 1.23, changePercentFormatted: "+1.23%"),
    ]

    static func detail(symbol: String = "AAPL") -> StockDetail {
        StockDetail(
            symbol: symbol, shortName: "Apple Inc.", longName: "Apple Incorporated",
            currency: "USD", exchangeName: "NASDAQ",
            regularMarketPrice: 189.84, priceFormatted: "189.84",
            regularMarketChange: 1.23, changeFormatted: "+1.23",
            regularMarketChangePercent: 0.65, changePercentFormatted: "+0.65%",
            regularMarketVolume: 52_000_000, volumeFormatted: "52.00M",
            marketCap: 2_940_000_000_000, marketCapFormatted: "2.94T",
            fiftyTwoWeekHigh: 199.62, fiftyTwoWeekHighFormatted: "199.62",
            fiftyTwoWeekLow: 164.08, fiftyTwoWeekLowFormatted: "164.08",
            averageVolume: 55_000_000, averageVolumeFormatted: "55.00M",
            sector: "Technology", industry: "Consumer Electronics"
        )
    }
}
#endif
