import XCTest
import Domain
@testable import Presentation

@MainActor
final class StockListViewModelTests: XCTestCase {
    private var mockUseCase: MockFetchMarketSummaryUseCase!
    private var sut: StockListViewModel!

    override func setUp() {
        super.setUp()
        mockUseCase = MockFetchMarketSummaryUseCase()
        sut = StockListViewModel(fetchMarketSummaryUseCase: mockUseCase)
    }

    override func tearDown() {
        sut.stopAutoRefresh()
        sut = nil
        mockUseCase = nil
        super.tearDown()
    }

    // MARK: - loadStocks

    func testLoadStocks_success_populatesStocks() async throws {
        // Given
        mockUseCase.stubbedResult = [makeStock("AAPL", name: "Apple"), makeStock("GOOGL", name: "Alphabet")]

        // When
        await sut.loadStocks()

        // Then
        XCTAssertEqual(sut.stocks.count, 2)
        XCTAssertEqual(sut.stocks[0].symbol, "AAPL")
        XCTAssertNil(sut.errorMessage)
    }

    func testLoadStocks_failure_setsErrorMessage() async throws {
        // Given
        mockUseCase.errorToThrow = PresentationTestError.forced

        // When
        await sut.loadStocks()

        // Then
        XCTAssertTrue(sut.stocks.isEmpty)
        XCTAssertNotNil(sut.errorMessage)
    }

    func testLoadStocks_setsIsLoadingFalseOnSuccess() async throws {
        // Given
        mockUseCase.stubbedResult = [makeStock("AAPL", name: "Apple")]

        // When
        await sut.loadStocks()

        // Then
        XCTAssertFalse(sut.isLoading)
    }

    func testLoadStocks_setsIsLoadingFalseOnFailure() async throws {
        // Given
        mockUseCase.errorToThrow = PresentationTestError.forced

        // When
        await sut.loadStocks()

        // Then
        XCTAssertFalse(sut.isLoading)
    }

    func testLoadStocks_callsUseCaseOnce() async throws {
        // Given
        // default mock state

        // When
        await sut.loadStocks()

        // Then
        XCTAssertEqual(mockUseCase.executeCallCount, 1)
    }

    func testLoadStocks_success_clearsExistingError() async throws {
        // Given
        mockUseCase.errorToThrow = PresentationTestError.forced
        await sut.loadStocks()
        XCTAssertNotNil(sut.errorMessage)

        // When
        mockUseCase.errorToThrow = nil
        mockUseCase.stubbedResult = [makeStock("AAPL", name: "Apple")]
        await sut.loadStocks()

        // Then
        XCTAssertNil(sut.errorMessage)
    }

    // MARK: - filteredStocks

    func testFilteredStocks_emptySearch_returnsAll() async throws {
        // Given
        mockUseCase.stubbedResult = [makeStock("AAPL", name: "Apple"), makeStock("GOOGL", name: "Alphabet")]
        await sut.loadStocks()

        // When
        sut.searchText = ""

        // Then
        XCTAssertEqual(sut.filteredStocks.count, 2)
    }

    func testFilteredStocks_filterBySymbol() async throws {
        // Given
        mockUseCase.stubbedResult = [makeStock("AAPL", name: "Apple"), makeStock("GOOGL", name: "Alphabet")]
        await sut.loadStocks()

        // When
        sut.searchText = "AAPL"

        // Then
        XCTAssertEqual(sut.filteredStocks.count, 1)
        XCTAssertEqual(sut.filteredStocks[0].symbol, "AAPL")
    }

    func testFilteredStocks_filterByName() async throws {
        // Given
        mockUseCase.stubbedResult = [makeStock("AAPL", name: "Apple Inc."), makeStock("MSFT", name: "Microsoft")]
        await sut.loadStocks()

        // When
        sut.searchText = "apple"

        // Then
        XCTAssertEqual(sut.filteredStocks.count, 1)
        XCTAssertEqual(sut.filteredStocks[0].symbol, "AAPL")
    }

    func testFilteredStocks_noMatch_returnsEmpty() async throws {
        // Given
        mockUseCase.stubbedResult = [makeStock("AAPL", name: "Apple")]
        await sut.loadStocks()

        // When
        sut.searchText = "XYZ"

        // Then
        XCTAssertTrue(sut.filteredStocks.isEmpty)
    }

    func testFilteredStocks_caseInsensitive() async throws {
        // Given
        mockUseCase.stubbedResult = [makeStock("AAPL", name: "Apple Inc.")]
        await sut.loadStocks()

        // When
        sut.searchText = "APPLE"

        // Then
        XCTAssertEqual(sut.filteredStocks.count, 1)
    }

    // MARK: - Auto-refresh lifecycle

    func testOnAppear_triggersStocksLoad() async throws {
        // Given
        mockUseCase.stubbedResult = [makeStock("AAPL", name: "Apple")]

        // When
        sut.onAppear()
        try await Task.sleep(for: .milliseconds(150))

        // Then
        XCTAssertFalse(sut.stocks.isEmpty)
    }

    func testOnDisappear_cancelsRefresh() async throws {
        // Given
        mockUseCase.stubbedResult = [makeStock("AAPL", name: "Apple")]
        sut.onAppear()
        try await Task.sleep(for: .milliseconds(150))
        let countBeforeCancel = mockUseCase.executeCallCount

        // When
        sut.onDisappear()
        try await Task.sleep(for: .milliseconds(50))

        // Then
        XCTAssertEqual(mockUseCase.executeCallCount, countBeforeCancel)
    }

    // MARK: - Helpers

    private func makeStock(_ symbol: String, name: String, change: Double = 1.0) -> Stock {
        Stock(id: symbol, symbol: symbol, shortName: name,
              exchangeName: "NASDAQ", currency: "USD",
              regularMarketPrice: 150, priceFormatted: "150.00",
              regularMarketChange: change, changeFormatted: String(format: "%+.2f", change),
              regularMarketChangePercent: change / 150 * 100,
              changePercentFormatted: String(format: "%+.2f%%", change / 150 * 100))
    }
}
