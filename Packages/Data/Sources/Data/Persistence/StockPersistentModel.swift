import SwiftData
import Domain

@Model
final class StockPersistentModel {
    @Attribute(.unique) var id: String
    var symbol: String
    var shortName: String
    var exchangeName: String
    var currency: String
    var regularMarketPrice: Double
    var priceFormatted: String
    var regularMarketChange: Double
    var changeFormatted: String
    var regularMarketChangePercent: Double
    var changePercentFormatted: String

    init(from stock: Stock) {
        id                         = stock.id
        symbol                     = stock.symbol
        shortName                  = stock.shortName
        exchangeName               = stock.exchangeName
        currency                   = stock.currency
        regularMarketPrice         = stock.regularMarketPrice
        priceFormatted             = stock.priceFormatted
        regularMarketChange        = stock.regularMarketChange
        changeFormatted            = stock.changeFormatted
        regularMarketChangePercent = stock.regularMarketChangePercent
        changePercentFormatted     = stock.changePercentFormatted
    }

    func toDomain() -> Stock {
        Stock(
            id: id,
            symbol: symbol,
            shortName: shortName,
            exchangeName: exchangeName,
            currency: currency,
            regularMarketPrice: regularMarketPrice,
            priceFormatted: priceFormatted,
            regularMarketChange: regularMarketChange,
            changeFormatted: changeFormatted,
            regularMarketChangePercent: regularMarketChangePercent,
            changePercentFormatted: changePercentFormatted
        )
    }
}
