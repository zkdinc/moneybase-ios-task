struct StockDetailDTO: Decodable {
    let quoteResponse: QuoteResponse

    struct QuoteResponse: Decodable {
        let result: [QuoteItem]?
    }

    struct QuoteItem: Decodable {
        let symbol: String?
        let shortName: String?
        let longName: String?
        let currency: String?
        let fullExchangeName: String?
        let regularMarketPrice: Double?
        let regularMarketChange: Double?
        let regularMarketChangePercent: Double?
        let regularMarketVolume: Double?
        let marketCap: Double?
        let fiftyTwoWeekHigh: Double?
        let fiftyTwoWeekLow: Double?
        let averageDailyVolume3Month: Double?
    }
}
