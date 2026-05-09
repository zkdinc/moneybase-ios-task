import Foundation
import Domain

enum StockDetailMapper {
    static func map(_ dto: StockDetailDTO) -> StockDetail? {
        guard let item = dto.quoteResponse.result?.first,
              let price = item.regularMarketPrice else { return nil }

        let change    = item.regularMarketChange ?? 0
        let changePct = item.regularMarketChangePercent ?? 0

        return StockDetail(
            symbol: item.symbol ?? "",
            shortName: item.shortName ?? item.symbol ?? "",
            longName: item.longName,
            currency: item.currency ?? "USD",
            exchangeName: item.fullExchangeName ?? "",
            regularMarketPrice: price,
            priceFormatted: String(format: "%.2f", price),
            regularMarketChange: change,
            changeFormatted: String(format: "%+.2f", change),
            regularMarketChangePercent: changePct,
            changePercentFormatted: String(format: "%+.2f%%", changePct),
            regularMarketVolume: item.regularMarketVolume,
            volumeFormatted: item.regularMarketVolume.map { formatNumber($0) },
            marketCap: item.marketCap,
            marketCapFormatted: item.marketCap.map { formatNumber($0) },
            fiftyTwoWeekHigh: item.fiftyTwoWeekHigh,
            fiftyTwoWeekHighFormatted: item.fiftyTwoWeekHigh.map { String(format: "%.2f", $0) },
            fiftyTwoWeekLow: item.fiftyTwoWeekLow,
            fiftyTwoWeekLowFormatted: item.fiftyTwoWeekLow.map { String(format: "%.2f", $0) },
            averageVolume: item.averageDailyVolume3Month,
            averageVolumeFormatted: item.averageDailyVolume3Month.map { formatNumber($0) },
            sector: nil,
            industry: nil
        )
    }

    private static func formatNumber(_ value: Double) -> String {
        switch value {
        case 1_000_000_000_000...: return String(format: "%.2fT", value / 1_000_000_000_000)
        case 1_000_000_000...:     return String(format: "%.2fB", value / 1_000_000_000)
        case 1_000_000...:         return String(format: "%.2fM", value / 1_000_000)
        case 1_000...:             return String(format: "%.2fK", value / 1_000)
        default:                   return String(format: "%.0f", value)
        }
    }
}
