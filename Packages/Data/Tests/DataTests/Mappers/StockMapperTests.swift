import XCTest
import Domain
@testable import Data

final class StockMapperTests: XCTestCase {

    func test_map_returnsNil_whenPriceMissing() {
        // Given
        let item = makeItem(symbol: "AAPL", price: nil)

        // When
        let result = StockMapper.map(item)

        // Then
        XCTAssertNil(result)
    }

    func test_map_returnsStock_whenPricePresent() {
        // Given
        let item = makeItem(symbol: "AAPL", shortName: "Apple Inc.",
                            exchange: "NASDAQ", currency: "USD",
                            price: .init(raw: 150.0, fmt: "150.00"),
                            change: .init(raw: 2.0, fmt: "+2.00"),
                            changePct: .init(raw: 0.013, fmt: "+1.33%"))

        // When
        let stock = StockMapper.map(item)

        // Then
        XCTAssertEqual(stock?.symbol, "AAPL")
        XCTAssertEqual(stock?.regularMarketPrice, 150.0)
        XCTAssertTrue(stock?.isPositiveChange == true)
    }

    func test_map_usesSymbol_whenShortNameIsNil() {
        // Given
        let item = makeItem(symbol: "AAPL", shortName: nil,
                            price: .init(raw: 150, fmt: "150.00"))

        // When
        let result = StockMapper.map(item)

        // Then
        XCTAssertEqual(result?.shortName, "AAPL")
    }

    func test_map_formatsPrice_whenFmtIsNil() {
        // Given
        let item = makeItem(symbol: "AAPL",
                            price: .init(raw: 150.1234, fmt: nil))

        // When
        let result = StockMapper.map(item)

        // Then
        XCTAssertEqual(result?.priceFormatted, "150.12")
    }

    func test_map_defaultsChangeToZero_whenNilAndNoPreviousClose() {
        // Given
        let item = makeItem(symbol: "AAPL",
                            price: .init(raw: 100, fmt: "100.00"),
                            change: nil, changePct: nil, previousClose: nil)

        // When
        let stock = StockMapper.map(item)

        // Then
        XCTAssertEqual(stock?.regularMarketChange, 0)
        XCTAssertEqual(stock?.regularMarketChangePercent, 0)
    }

    func test_map_computesChangeFromPreviousClose_whenChangeFieldsMissing() {
        // Given
        let item = makeItem(symbol: "AAPL",
                            price: .init(raw: 7398.93, fmt: "7,398.93"),
                            change: nil, changePct: nil,
                            previousClose: .init(raw: 7337.11, fmt: "7,337.11"))

        // When
        let stock = StockMapper.map(item)

        // Then
        XCTAssertEqual(stock?.regularMarketChange ?? 0, 7398.93 - 7337.11, accuracy: 0.01)
        XCTAssertEqual(stock?.regularMarketChangePercent ?? 0, (61.82 / 7337.11) * 100, accuracy: 0.01)
        XCTAssertTrue(stock?.isPositiveChange == true)
    }

    func test_map_prefersExplicitChange_overComputedFromPreviousClose() {
        // Given
        let item = makeItem(symbol: "AAPL",
                            price: .init(raw: 150, fmt: "150.00"),
                            change: .init(raw: 5.0, fmt: "+5.00"),
                            changePct: .init(raw: 3.45, fmt: "+3.45%"),
                            previousClose: .init(raw: 100, fmt: "100.00"))

        // When
        let stock = StockMapper.map(item)

        // Then
        XCTAssertEqual(stock?.regularMarketChange, 5.0)
        XCTAssertEqual(stock?.regularMarketChangePercent, 3.45)
    }

    func test_map_formatsChange_whenFmtIsNil() {
        // Given
        let item = makeItem(symbol: "AAPL",
                            price: .init(raw: 100, fmt: "100.00"),
                            change: .init(raw: 1.5, fmt: nil),
                            changePct: .init(raw: 0.5, fmt: nil))

        // When
        let stock = StockMapper.map(item)

        // Then
        XCTAssertEqual(stock?.changeFormatted, "+1.50")
        XCTAssertEqual(stock?.changePercentFormatted, "+0.50%")
    }

    func test_map_defaultsExchangeAndCurrency_whenNil() {
        // Given
        let item = makeItem(symbol: "AAPL", exchange: nil, currency: nil,
                            price: .init(raw: 100, fmt: "100.00"))

        // When
        let stock = StockMapper.map(item)

        // Then
        XCTAssertEqual(stock?.exchangeName, "")
        XCTAssertEqual(stock?.currency, "USD")
    }

    // MARK: - Helpers

    private func makeItem(
        symbol: String = "TEST",
        shortName: String? = "Test Corp",
        exchange: String? = "NYSE",
        currency: String? = "USD",
        price: MarketSummaryDTO.PriceValue? = .init(raw: 100, fmt: "100.00"),
        change: MarketSummaryDTO.PriceValue? = .init(raw: 0, fmt: "0.00"),
        changePct: MarketSummaryDTO.PriceValue? = .init(raw: 0, fmt: "0.00%"),
        previousClose: MarketSummaryDTO.PriceValue? = nil
    ) -> MarketSummaryDTO.MarketItem {
        MarketSummaryDTO.MarketItem(
            symbol: symbol, shortName: shortName,
            fullExchangeName: exchange, currency: currency,
            regularMarketPrice: price,
            regularMarketChange: change,
            regularMarketChangePercent: changePct,
            regularMarketPreviousClose: previousClose
        )
    }
}
