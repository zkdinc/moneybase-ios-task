struct MarketSummaryDTO: Decodable {
    let marketSummaryAndSparkResponse: Wrapper

    struct Wrapper: Decodable {
        let result: [MarketItem]?
        let error: String?
    }

    struct MarketItem: Decodable {
        let symbol: String
        let shortName: String?
        let fullExchangeName: String?
        let currency: String?
        let regularMarketPrice: PriceValue?
        let regularMarketChange: PriceValue?
        let regularMarketChangePercent: PriceValue?
        let regularMarketPreviousClose: PriceValue?
    }

    struct PriceValue: Decodable {
        let raw: Double
        let fmt: String?
    }
}
