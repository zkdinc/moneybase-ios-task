import XCTest
import SwiftData
import Domain
@testable import Data

@available(macOS 14, iOS 17, *)
final class LocalStockDataSourceTests: XCTestCase {
    private var container: ModelContainer!
    private var sut: LocalStockDataSource!

    override func setUp() async throws {
        try await super.setUp()
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(
            for: StockPersistentModel.self, StockDetailPersistentModel.self,
            configurations: config
        )
        sut = LocalStockDataSource(modelContainer: container)
    }

    override func tearDown() async throws {
        sut = nil
        container = nil
        try await super.tearDown()
    }

    // MARK: - fetchStocks

    func test_fetchStocks_returnsEmpty_initially() async {
        // Given
        // empty in-memory store from setUp

        // When
        let stocks = await sut.fetchStocks()

        // Then
        XCTAssertTrue(stocks.isEmpty)
    }

    func test_saveAndFetchStocks_returnsSavedItems() async {
        // Given
        await sut.saveStocks([makeStock("AAPL"), makeStock("TSLA")])

        // When
        let result = await sut.fetchStocks()

        // Then
        XCTAssertEqual(result.count, 2)
        XCTAssertTrue(result.map(\.symbol).contains("AAPL"))
        XCTAssertTrue(result.map(\.symbol).contains("TSLA"))
    }

    func test_saveStocks_replacesExistingItems() async {
        // Given
        await sut.saveStocks([makeStock("AAPL"), makeStock("TSLA")])

        // When
        await sut.saveStocks([makeStock("MSFT")])
        let result = await sut.fetchStocks()

        // Then
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.symbol, "MSFT")
    }

    func test_saveStocks_withEmpty_clearsAll() async {
        // Given
        await sut.saveStocks([makeStock("AAPL")])

        // When
        await sut.saveStocks([])
        let result = await sut.fetchStocks()

        // Then
        XCTAssertTrue(result.isEmpty)
    }

    // MARK: - fetchStockDetail

    func test_fetchStockDetail_returnsNil_forUnknownSymbol() async {
        // Given
        // empty store

        // When
        let result = await sut.fetchStockDetail(symbol: "UNKNOWN")

        // Then
        XCTAssertNil(result)
    }

    func test_saveAndFetchStockDetail_returnsSavedItem() async {
        // Given
        await sut.saveStockDetail(makeDetail("AAPL", price: 150))

        // When
        let result = await sut.fetchStockDetail(symbol: "AAPL")

        // Then
        XCTAssertEqual(result?.symbol, "AAPL")
        XCTAssertEqual(result?.regularMarketPrice, 150)
    }

    func test_saveStockDetail_updatesExistingEntry() async {
        // Given
        await sut.saveStockDetail(makeDetail("AAPL", price: 150))

        // When
        await sut.saveStockDetail(makeDetail("AAPL", price: 200))
        let result = await sut.fetchStockDetail(symbol: "AAPL")

        // Then
        XCTAssertEqual(result?.regularMarketPrice, 200)
    }

    func test_fetchStockDetail_returnsCorrectSymbol_whenMultipleSaved() async {
        // Given
        await sut.saveStockDetail(makeDetail("AAPL"))
        await sut.saveStockDetail(makeDetail("MSFT"))

        // When
        let apple = await sut.fetchStockDetail(symbol: "AAPL")
        let msft = await sut.fetchStockDetail(symbol: "MSFT")

        // Then
        XCTAssertEqual(apple?.symbol, "AAPL")
        XCTAssertEqual(msft?.symbol, "MSFT")
    }

    // MARK: - Helpers

    private func makeStock(_ symbol: String) -> Stock {
        Stock(id: symbol, symbol: symbol, shortName: symbol, exchangeName: "NYSE", currency: "USD",
              regularMarketPrice: 100, priceFormatted: "100.00",
              regularMarketChange: 1, changeFormatted: "+1.00",
              regularMarketChangePercent: 1, changePercentFormatted: "+1.00%")
    }

    private func makeDetail(_ symbol: String, price: Double = 150) -> StockDetail {
        StockDetail(symbol: symbol, shortName: "\(symbol) Inc.", longName: nil,
                    currency: "USD", exchangeName: "NASDAQ",
                    regularMarketPrice: price, priceFormatted: String(format: "%.2f", price),
                    regularMarketChange: 1, changeFormatted: "+1.00",
                    regularMarketChangePercent: 0.5, changePercentFormatted: "+0.50%",
                    regularMarketVolume: nil, volumeFormatted: nil,
                    marketCap: nil, marketCapFormatted: nil,
                    fiftyTwoWeekHigh: nil, fiftyTwoWeekHighFormatted: nil,
                    fiftyTwoWeekLow: nil, fiftyTwoWeekLowFormatted: nil,
                    averageVolume: nil, averageVolumeFormatted: nil,
                    sector: nil, industry: nil)
    }
}
