import XCTest
import Domain

final class FetchStockDetailUseCaseTests: XCTestCase {
    private var repository: MockStockRepository!
    private var sut: FetchStockDetailUseCase!

    override func setUp() {
        super.setUp()
        repository = MockStockRepository()
        sut = FetchStockDetailUseCase(repository: repository)
    }

    override func tearDown() {
        sut = nil
        repository = nil
        super.tearDown()
    }

    func testExecute_success_returnsStockDetail() async throws {
        // Given
        repository.stubbedDetail = makeStockDetail("AAPL")

        // When
        let result = try await sut.execute(symbol: "AAPL")

        // Then
        XCTAssertEqual(result.symbol, "AAPL")
    }

    func testExecute_callsRepositoryWithCorrectSymbol() async throws {
        // Given
        repository.stubbedDetail = makeStockDetail("AAPL")

        // When
        _ = try await sut.execute(symbol: "AAPL")

        // Then
        XCTAssertEqual(repository.fetchStockDetailCallCount, 1)
        XCTAssertEqual(repository.lastFetchedSymbol, "AAPL")
    }

    func testExecute_propagatesRepositoryError() async {
        // Given
        repository.errorToThrow = TestError.forced

        // When / Then
        do {
            _ = try await sut.execute(symbol: "UNKNOWN")
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is TestError)
        }
    }

    func testExecute_passesSymbolToRepository() async throws {
        // Given
        repository.stubbedDetail = makeStockDetail("MSFT")

        // When
        _ = try? await sut.execute(symbol: "MSFT")

        // Then
        XCTAssertEqual(repository.lastFetchedSymbol, "MSFT")
    }

    private func makeStockDetail(_ symbol: String) -> StockDetail {
        StockDetail(symbol: symbol, shortName: "\(symbol) Inc.", longName: nil,
                    currency: "USD", exchangeName: "NASDAQ",
                    regularMarketPrice: 189, priceFormatted: "189.00",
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
