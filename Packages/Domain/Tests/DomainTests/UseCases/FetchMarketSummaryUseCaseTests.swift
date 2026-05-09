import XCTest
import Domain

final class FetchMarketSummaryUseCaseTests: XCTestCase {
    private var repository: MockStockRepository!
    private var sut: FetchMarketSummaryUseCase!

    override func setUp() {
        super.setUp()
        repository = MockStockRepository()
        sut = FetchMarketSummaryUseCase(repository: repository)
    }

    override func tearDown() {
        sut = nil
        repository = nil
        super.tearDown()
    }

    func testExecute_success_returnsStocks() async throws {
        // Given
        repository.stubbedStocks = [makeStock("AAPL"), makeStock("GOOGL")]

        // When
        let result = try await sut.execute()

        // Then
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0].symbol, "AAPL")
    }

    func testExecute_callsRepositoryOnce() async throws {
        // Given
        // default mock state — no stubs needed

        // When
        _ = try? await sut.execute()

        // Then
        XCTAssertEqual(repository.fetchMarketSummaryCallCount, 1)
    }

    func testExecute_propagatesRepositoryError() async {
        // Given
        repository.errorToThrow = TestError.forced

        // When / Then
        do {
            _ = try await sut.execute()
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is TestError)
        }
    }

    func testExecute_emptyResult() async throws {
        // Given
        repository.stubbedStocks = []

        // When
        let result = try await sut.execute()

        // Then
        XCTAssertTrue(result.isEmpty)
    }

    private func makeStock(_ symbol: String) -> Stock {
        Stock(id: symbol, symbol: symbol, shortName: "\(symbol) Corp",
              exchangeName: "NYSE", currency: "USD",
              regularMarketPrice: 100, priceFormatted: "100.00",
              regularMarketChange: 1, changeFormatted: "+1.00",
              regularMarketChangePercent: 1, changePercentFormatted: "+1.00%")
    }
}
