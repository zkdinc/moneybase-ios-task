import XCTest
import SwiftData
import Domain
@testable import Data

@available(macOS 14, iOS 17, *)
final class StockRepositoryTests: XCTestCase {
    private var dataSource: MockRemoteStockDataSource!
    private var container: ModelContainer!
    private var localDataSource: LocalStockDataSource!
    private var sut: StockRepository!

    override func setUp() async throws {
        try await super.setUp()
        dataSource = MockRemoteStockDataSource()
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(
            for: StockPersistentModel.self, StockDetailPersistentModel.self,
            configurations: config
        )
        localDataSource = LocalStockDataSource(modelContainer: container)
        sut = StockRepository(dataSource: dataSource, localDataSource: localDataSource)
    }

    override func tearDown() async throws {
        sut = nil
        localDataSource = nil
        container = nil
        dataSource = nil
        try await super.tearDown()
    }

    func test_fetchMarketSummary_returnsMappedStocksFromNetwork() async throws {
        // Given
        dataSource.stubbedMarketSummary = MarketSummaryDTO(
            marketSummaryAndSparkResponse: .init(result: [makeMarketItem("AAPL")], error: nil)
        )

        // When
        let stocks = try await sut.fetchMarketSummary()

        // Then
        XCTAssertEqual(stocks.count, 1)
        XCTAssertEqual(stocks.first?.symbol, "AAPL")
    }

    func test_fetchMarketSummary_returnsCacheWhenNotEmpty() async throws {
        // Given
        dataSource.stubbedMarketSummary = MarketSummaryDTO(
            marketSummaryAndSparkResponse: .init(result: [makeMarketItem("AAPL")], error: nil)
        )
        _ = try await sut.fetchMarketSummary()

        // When
        let stocks = try await sut.fetchMarketSummary()

        // Then
        XCTAssertEqual(stocks.count, 1)
        XCTAssertEqual(stocks.first?.symbol, "AAPL")
    }

    func test_fetchMarketSummary_propagatesNetworkError() async {
        // Given
        dataSource.shouldThrow = true

        // When / Then
        do {
            _ = try await sut.fetchMarketSummary()
            XCTFail("Expected error")
        } catch {
            XCTAssertTrue(error is DataTestError)
        }
    }

    func test_fetchStockDetail_throwsWhenPriceMissing() async throws {
        // Given
        dataSource.stubbedStockDetail = StockDetailDTO(
            quoteResponse: .init(result: [
                .init(symbol: "AAPL", shortName: nil, longName: nil,
                      currency: nil, fullExchangeName: nil,
                      regularMarketPrice: nil,
                      regularMarketChange: nil, regularMarketChangePercent: nil,
                      regularMarketVolume: nil, marketCap: nil,
                      fiftyTwoWeekHigh: nil, fiftyTwoWeekLow: nil,
                      averageDailyVolume3Month: nil)
            ])
        )

        // When / Then
        do {
            _ = try await sut.fetchStockDetail(symbol: "AAPL")
            XCTFail("Expected error")
        } catch {
            XCTAssertNotNil(error)
        }
    }

    func test_fetchStockDetail_returnsMappedDetail_fromNetwork() async throws {
        // Given
        dataSource.stubbedStockDetail = StockDetailDTO(
            quoteResponse: .init(result: [
                .init(symbol: "TSLA", shortName: "Tesla", longName: nil,
                      currency: "USD", fullExchangeName: "NASDAQ",
                      regularMarketPrice: 250,
                      regularMarketChange: 5, regularMarketChangePercent: 2.0,
                      regularMarketVolume: nil, marketCap: nil,
                      fiftyTwoWeekHigh: nil, fiftyTwoWeekLow: nil,
                      averageDailyVolume3Month: nil)
            ])
        )

        // When
        let detail = try await sut.fetchStockDetail(symbol: "TSLA")

        // Then
        XCTAssertEqual(detail.symbol, "TSLA")
        XCTAssertEqual(detail.regularMarketPrice, 250)
    }

    func test_fetchStockDetail_returnsCachedDetail_onSecondCall() async throws {
        // Given
        dataSource.stubbedStockDetail = StockDetailDTO(
            quoteResponse: .init(result: [
                .init(symbol: "AAPL", shortName: "Apple", longName: nil,
                      currency: "USD", fullExchangeName: "NASDAQ",
                      regularMarketPrice: 150,
                      regularMarketChange: 1, regularMarketChangePercent: 0.5,
                      regularMarketVolume: nil, marketCap: nil,
                      fiftyTwoWeekHigh: nil, fiftyTwoWeekLow: nil,
                      averageDailyVolume3Month: nil)
            ])
        )
        _ = try await sut.fetchStockDetail(symbol: "AAPL")

        // When
        let detail = try await sut.fetchStockDetail(symbol: "AAPL")

        // Then
        XCTAssertEqual(detail.symbol, "AAPL")
        XCTAssertEqual(detail.regularMarketPrice, 150)
    }

    // MARK: - Helpers

    private func makeMarketItem(_ symbol: String) -> MarketSummaryDTO.MarketItem {
        MarketSummaryDTO.MarketItem(
            symbol: symbol,
            shortName: "Apple",
            fullExchangeName: "NASDAQ",
            currency: "USD",
            regularMarketPrice: .init(raw: 150, fmt: "150.00"),
            regularMarketChange: .init(raw: 1, fmt: "+1.00"),
            regularMarketChangePercent: .init(raw: 0.01, fmt: "+1.00%"),
            regularMarketPreviousClose: nil
        )
    }
}
