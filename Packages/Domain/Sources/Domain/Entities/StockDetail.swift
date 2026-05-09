public struct StockDetail: Sendable, Equatable {
    public let symbol: String
    public let shortName: String
    public let longName: String?
    public let currency: String
    public let exchangeName: String
    public let regularMarketPrice: Double
    public let priceFormatted: String
    public let regularMarketChange: Double
    public let changeFormatted: String
    public let regularMarketChangePercent: Double
    public let changePercentFormatted: String
    public let regularMarketVolume: Double?
    public let volumeFormatted: String?
    public let marketCap: Double?
    public let marketCapFormatted: String?
    public let fiftyTwoWeekHigh: Double?
    public let fiftyTwoWeekHighFormatted: String?
    public let fiftyTwoWeekLow: Double?
    public let fiftyTwoWeekLowFormatted: String?
    public let averageVolume: Double?
    public let averageVolumeFormatted: String?
    public let sector: String?
    public let industry: String?

    public var isPositiveChange: Bool { regularMarketChange >= 0 }

    public init(
        symbol: String, shortName: String, longName: String?,
        currency: String, exchangeName: String,
        regularMarketPrice: Double, priceFormatted: String,
        regularMarketChange: Double, changeFormatted: String,
        regularMarketChangePercent: Double, changePercentFormatted: String,
        regularMarketVolume: Double?, volumeFormatted: String?,
        marketCap: Double?, marketCapFormatted: String?,
        fiftyTwoWeekHigh: Double?, fiftyTwoWeekHighFormatted: String?,
        fiftyTwoWeekLow: Double?, fiftyTwoWeekLowFormatted: String?,
        averageVolume: Double?, averageVolumeFormatted: String?,
        sector: String?, industry: String?
    ) {
        self.symbol = symbol
        self.shortName = shortName
        self.longName = longName
        self.currency = currency
        self.exchangeName = exchangeName
        self.regularMarketPrice = regularMarketPrice
        self.priceFormatted = priceFormatted
        self.regularMarketChange = regularMarketChange
        self.changeFormatted = changeFormatted
        self.regularMarketChangePercent = regularMarketChangePercent
        self.changePercentFormatted = changePercentFormatted
        self.regularMarketVolume = regularMarketVolume
        self.volumeFormatted = volumeFormatted
        self.marketCap = marketCap
        self.marketCapFormatted = marketCapFormatted
        self.fiftyTwoWeekHigh = fiftyTwoWeekHigh
        self.fiftyTwoWeekHighFormatted = fiftyTwoWeekHighFormatted
        self.fiftyTwoWeekLow = fiftyTwoWeekLow
        self.fiftyTwoWeekLowFormatted = fiftyTwoWeekLowFormatted
        self.averageVolume = averageVolume
        self.averageVolumeFormatted = averageVolumeFormatted
        self.sector = sector
        self.industry = industry
    }
}
