import XCTest
@testable import Data
import Domain

final class StockDetailMapperTests: XCTestCase {

    // MARK: - Nil / empty guards

    func test_map_returnsNil_whenResultIsNil() {
        // Given
        let dto = StockDetailDTO(quoteResponse: .init(result: nil))

        // When
        let result = StockDetailMapper.map(dto)

        // Then
        XCTAssertNil(result)
    }

    func test_map_returnsNil_whenResultIsEmpty() {
        // Given
        let dto = StockDetailDTO(quoteResponse: .init(result: []))

        // When
        let result = StockDetailMapper.map(dto)

        // Then
        XCTAssertNil(result)
    }

    func test_map_returnsNil_whenPriceMissing() {
        // Given
        let dto = makeDTO(price: nil)

        // When
        let result = StockDetailMapper.map(dto)

        // Then
        XCTAssertNil(result)
    }

    // MARK: - Full mapping

    func test_map_mapsAllPresentFields() {
        // Given
        let dto = makeDTO(
            symbol: "AAPL", shortName: "Apple", longName: "Apple Inc.",
            currency: "USD", exchange: "NASDAQ",
            price: 150.0, change: 1.5, changePct: 1.0,
            volume: 50_000_000, marketCap: 2_940_000_000_000,
            high52: 199.62, low52: 164.08, avgVol: 55_000_000
        )

        // When
        let result = StockDetailMapper.map(dto)!

        // Then
        XCTAssertEqual(result.symbol, "AAPL")
        XCTAssertEqual(result.shortName, "Apple")
        XCTAssertEqual(result.longName, "Apple Inc.")
        XCTAssertEqual(result.currency, "USD")
        XCTAssertEqual(result.exchangeName, "NASDAQ")
        XCTAssertEqual(result.regularMarketPrice, 150.0)
        XCTAssertEqual(result.priceFormatted, "150.00")
        XCTAssertEqual(result.regularMarketChange, 1.5)
        XCTAssertEqual(result.changeFormatted, "+1.50")
        XCTAssertEqual(result.regularMarketChangePercent, 1.0)
        XCTAssertEqual(result.regularMarketVolume, 50_000_000)
        XCTAssertEqual(result.marketCap, 2_940_000_000_000)
        XCTAssertEqual(result.fiftyTwoWeekHigh, 199.62)
        XCTAssertEqual(result.fiftyTwoWeekHighFormatted, "199.62")
        XCTAssertEqual(result.fiftyTwoWeekLow, 164.08)
        XCTAssertEqual(result.averageVolume, 55_000_000)
    }

    // MARK: - Nil optional defaults

    func test_map_defaultsChangeToZero_whenNil() {
        // Given
        let dto = makeDTO(price: 100, change: nil, changePct: nil)

        // When
        let result = StockDetailMapper.map(dto)!

        // Then
        XCTAssertEqual(result.regularMarketChange, 0)
        XCTAssertEqual(result.regularMarketChangePercent, 0)
    }

    func test_map_defaultsSymbolToEmpty_whenNil() {
        // Given
        let dto = makeDTO(symbol: nil, price: 100)

        // When
        let result = StockDetailMapper.map(dto)!

        // Then
        XCTAssertEqual(result.symbol, "")
    }

    func test_map_fallsBackShortNameToSymbol_whenNil() {
        // Given
        let dto = makeDTO(symbol: "AAPL", shortName: nil, price: 100)

        // When
        let result = StockDetailMapper.map(dto)!

        // Then
        XCTAssertEqual(result.shortName, "AAPL")
    }

    func test_map_defaultsCurrencyToUSD_whenNil() {
        // Given
        let dto = makeDTO(currency: nil, price: 100)

        // When
        let result = StockDetailMapper.map(dto)!

        // Then
        XCTAssertEqual(result.currency, "USD")
    }

    func test_map_defaultsExchangeToEmpty_whenNil() {
        // Given
        let dto = makeDTO(exchange: nil, price: 100)

        // When
        let result = StockDetailMapper.map(dto)!

        // Then
        XCTAssertEqual(result.exchangeName, "")
    }

    func test_map_nilOptionalFields_areNilInResult() {
        // Given
        let dto = makeDTO(price: 100)

        // When
        let result = StockDetailMapper.map(dto)!

        // Then
        XCTAssertNil(result.regularMarketVolume)
        XCTAssertNil(result.volumeFormatted)
        XCTAssertNil(result.marketCap)
        XCTAssertNil(result.marketCapFormatted)
        XCTAssertNil(result.fiftyTwoWeekHigh)
        XCTAssertNil(result.fiftyTwoWeekLow)
        XCTAssertNil(result.averageVolume)
    }

    // MARK: - formatNumber

    func test_formatNumber_trillions() {
        // Given
        let dto = makeDTO(price: 100, marketCap: 2_500_000_000_000)

        // When
        let result = StockDetailMapper.map(dto)!

        // Then
        XCTAssertEqual(result.marketCapFormatted, "2.50T")
    }

    func test_formatNumber_billions() {
        // Given
        let dto = makeDTO(price: 100, marketCap: 2_500_000_000)

        // When
        let result = StockDetailMapper.map(dto)!

        // Then
        XCTAssertEqual(result.marketCapFormatted, "2.50B")
    }

    func test_formatNumber_millions() {
        // Given
        let dto = makeDTO(price: 100, volume: 5_000_000)

        // When
        let result = StockDetailMapper.map(dto)!

        // Then
        XCTAssertEqual(result.volumeFormatted, "5.00M")
    }

    func test_formatNumber_thousands() {
        // Given
        let dto = makeDTO(price: 100, volume: 5_000)

        // When
        let result = StockDetailMapper.map(dto)!

        // Then
        XCTAssertEqual(result.volumeFormatted, "5.00K")
    }

    func test_formatNumber_lessThanThousand() {
        // Given
        let dto = makeDTO(price: 100, volume: 500)

        // When
        let result = StockDetailMapper.map(dto)!

        // Then
        XCTAssertEqual(result.volumeFormatted, "500")
    }

    // MARK: - Helpers

    private func makeDTO(
        symbol: String? = "AAPL",
        shortName: String? = "Apple",
        longName: String? = nil,
        currency: String? = "USD",
        exchange: String? = "NASDAQ",
        price: Double? = 150,
        change: Double? = 1.0,
        changePct: Double? = 0.5,
        volume: Double? = nil,
        marketCap: Double? = nil,
        high52: Double? = nil,
        low52: Double? = nil,
        avgVol: Double? = nil
    ) -> StockDetailDTO {
        StockDetailDTO(quoteResponse: .init(result: [
            .init(symbol: symbol, shortName: shortName, longName: longName,
                  currency: currency, fullExchangeName: exchange,
                  regularMarketPrice: price,
                  regularMarketChange: change,
                  regularMarketChangePercent: changePct,
                  regularMarketVolume: volume,
                  marketCap: marketCap,
                  fiftyTwoWeekHigh: high52,
                  fiftyTwoWeekLow: low52,
                  averageDailyVolume3Month: avgVol)
        ]))
    }
}
