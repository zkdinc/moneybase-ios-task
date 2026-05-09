import Foundation
import Domain

enum StockMapper {
    static func map(_ item: MarketSummaryDTO.MarketItem) -> Stock? {
        guard let price = item.regularMarketPrice?.raw else { return nil }

        let change: Double = item.regularMarketChange?.raw ?? {
            guard let prevClose = item.regularMarketPreviousClose?.raw else { return 0 }
            return price - prevClose
        }()

        let changePct: Double = item.regularMarketChangePercent?.raw ?? {
            guard let prevClose = item.regularMarketPreviousClose?.raw, prevClose != 0 else { return 0 }
            return (change / prevClose) * 100
        }()

        return Stock(
            id: item.symbol,
            symbol: item.symbol,
            shortName: item.shortName ?? item.symbol,
            exchangeName: item.fullExchangeName ?? "",
            currency: item.currency ?? "USD",
            regularMarketPrice: price,
            priceFormatted: item.regularMarketPrice?.fmt ?? String(format: "%.2f", price),
            regularMarketChange: change,
            changeFormatted: item.regularMarketChange?.fmt ?? String(format: "%+.2f", change),
            regularMarketChangePercent: changePct,
            changePercentFormatted: item.regularMarketChangePercent?.fmt ?? String(format: "%+.2f%%", changePct)
        )
    }
}
