public struct Stock: Identifiable, Equatable, Sendable {
    public let id: String
    public let symbol: String
    public let shortName: String
    public let exchangeName: String
    public let currency: String
    public let regularMarketPrice: Double
    public let priceFormatted: String
    public let regularMarketChange: Double
    public let changeFormatted: String
    public let regularMarketChangePercent: Double
    public let changePercentFormatted: String

    public var isPositiveChange: Bool { regularMarketChange >= 0 }

    public init(
        id: String, symbol: String, shortName: String,
        exchangeName: String, currency: String,
        regularMarketPrice: Double, priceFormatted: String,
        regularMarketChange: Double, changeFormatted: String,
        regularMarketChangePercent: Double, changePercentFormatted: String
    ) {
        self.id = id
        self.symbol = symbol
        self.shortName = shortName
        self.exchangeName = exchangeName
        self.currency = currency
        self.regularMarketPrice = regularMarketPrice
        self.priceFormatted = priceFormatted
        self.regularMarketChange = regularMarketChange
        self.changeFormatted = changeFormatted
        self.regularMarketChangePercent = regularMarketChangePercent
        self.changePercentFormatted = changePercentFormatted
    }
}
