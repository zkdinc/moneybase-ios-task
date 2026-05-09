import SwiftData
import Domain

@Model
final class StockDetailPersistentModel {
    @Attribute(.unique) var symbol: String
    var shortName: String
    var longName: String?
    var currency: String
    var exchangeName: String
    var regularMarketPrice: Double
    var priceFormatted: String
    var regularMarketChange: Double
    var changeFormatted: String
    var regularMarketChangePercent: Double
    var changePercentFormatted: String
    var regularMarketVolume: Double?
    var volumeFormatted: String?
    var marketCap: Double?
    var marketCapFormatted: String?
    var fiftyTwoWeekHigh: Double?
    var fiftyTwoWeekHighFormatted: String?
    var fiftyTwoWeekLow: Double?
    var fiftyTwoWeekLowFormatted: String?
    var averageVolume: Double?
    var averageVolumeFormatted: String?
    var sector: String?
    var industry: String?

    init(from detail: StockDetail) {
        symbol                     = detail.symbol
        shortName                  = detail.shortName
        longName                   = detail.longName
        currency                   = detail.currency
        exchangeName               = detail.exchangeName
        regularMarketPrice         = detail.regularMarketPrice
        priceFormatted             = detail.priceFormatted
        regularMarketChange        = detail.regularMarketChange
        changeFormatted            = detail.changeFormatted
        regularMarketChangePercent = detail.regularMarketChangePercent
        changePercentFormatted     = detail.changePercentFormatted
        regularMarketVolume        = detail.regularMarketVolume
        volumeFormatted            = detail.volumeFormatted
        marketCap                  = detail.marketCap
        marketCapFormatted         = detail.marketCapFormatted
        fiftyTwoWeekHigh           = detail.fiftyTwoWeekHigh
        fiftyTwoWeekHighFormatted  = detail.fiftyTwoWeekHighFormatted
        fiftyTwoWeekLow            = detail.fiftyTwoWeekLow
        fiftyTwoWeekLowFormatted   = detail.fiftyTwoWeekLowFormatted
        averageVolume              = detail.averageVolume
        averageVolumeFormatted     = detail.averageVolumeFormatted
        sector                     = detail.sector
        industry                   = detail.industry
    }

    func update(from detail: StockDetail) {
        shortName                  = detail.shortName
        longName                   = detail.longName
        currency                   = detail.currency
        exchangeName               = detail.exchangeName
        regularMarketPrice         = detail.regularMarketPrice
        priceFormatted             = detail.priceFormatted
        regularMarketChange        = detail.regularMarketChange
        changeFormatted            = detail.changeFormatted
        regularMarketChangePercent = detail.regularMarketChangePercent
        changePercentFormatted     = detail.changePercentFormatted
        regularMarketVolume        = detail.regularMarketVolume
        volumeFormatted            = detail.volumeFormatted
        marketCap                  = detail.marketCap
        marketCapFormatted         = detail.marketCapFormatted
        fiftyTwoWeekHigh           = detail.fiftyTwoWeekHigh
        fiftyTwoWeekHighFormatted  = detail.fiftyTwoWeekHighFormatted
        fiftyTwoWeekLow            = detail.fiftyTwoWeekLow
        fiftyTwoWeekLowFormatted   = detail.fiftyTwoWeekLowFormatted
        averageVolume              = detail.averageVolume
        averageVolumeFormatted     = detail.averageVolumeFormatted
        sector                     = detail.sector
        industry                   = detail.industry
    }

    func toDomain() -> StockDetail {
        StockDetail(
            symbol: symbol,
            shortName: shortName,
            longName: longName,
            currency: currency,
            exchangeName: exchangeName,
            regularMarketPrice: regularMarketPrice,
            priceFormatted: priceFormatted,
            regularMarketChange: regularMarketChange,
            changeFormatted: changeFormatted,
            regularMarketChangePercent: regularMarketChangePercent,
            changePercentFormatted: changePercentFormatted,
            regularMarketVolume: regularMarketVolume,
            volumeFormatted: volumeFormatted,
            marketCap: marketCap,
            marketCapFormatted: marketCapFormatted,
            fiftyTwoWeekHigh: fiftyTwoWeekHigh,
            fiftyTwoWeekHighFormatted: fiftyTwoWeekHighFormatted,
            fiftyTwoWeekLow: fiftyTwoWeekLow,
            fiftyTwoWeekLowFormatted: fiftyTwoWeekLowFormatted,
            averageVolume: averageVolume,
            averageVolumeFormatted: averageVolumeFormatted,
            sector: sector,
            industry: industry
        )
    }
}
