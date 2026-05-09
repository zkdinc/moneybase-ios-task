import XCTest
import Domain
@testable import Presentation

@MainActor
final class StockDetailViewModelTests: XCTestCase {
    private var mockUseCase: MockFetchStockDetailUseCase!
    private var sut: StockDetailViewModel!

    override func setUp() {
        super.setUp()
        mockUseCase = MockFetchStockDetailUseCase()
        sut = StockDetailViewModel(fetchStockDetailUseCase: mockUseCase, symbol: "AAPL")
    }

    override func tearDown() {
        sut.onDisappear()
        sut = nil
        mockUseCase = nil
        super.tearDown()
    }

    // MARK: - Initialisation

    func testInitialSymbol() {
        // Given / When
        // sut created in setUp with symbol "AAPL"

        // Then
        XCTAssertEqual(sut.symbol, "AAPL")
    }

    func testInitialState_isNotLoading() {
        // Given / When
        // sut freshly created in setUp

        // Then
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.stockDetail)
        XCTAssertNil(sut.errorMessage)
    }

    // MARK: - loadDetail

    func testLoadDetail_success_populatesDetail() async throws {
        // Given
        mockUseCase.stubbedDetail = makeStockDetail("AAPL")

        // When
        await sut.loadDetail()

        // Then
        XCTAssertNotNil(sut.stockDetail)
        XCTAssertEqual(sut.stockDetail?.symbol, "AAPL")
        XCTAssertNil(sut.errorMessage)
    }

    func testLoadDetail_failure_setsErrorMessage() async throws {
        // Given
        mockUseCase.errorToThrow = PresentationTestError.forced

        // When
        await sut.loadDetail()

        // Then
        XCTAssertNil(sut.stockDetail)
        XCTAssertNotNil(sut.errorMessage)
    }

    func testLoadDetail_setsIsLoadingFalseOnSuccess() async throws {
        // Given
        mockUseCase.stubbedDetail = makeStockDetail("AAPL")

        // When
        await sut.loadDetail()

        // Then
        XCTAssertFalse(sut.isLoading)
    }

    func testLoadDetail_setsIsLoadingFalseOnFailure() async throws {
        // Given
        mockUseCase.errorToThrow = PresentationTestError.forced

        // When
        await sut.loadDetail()

        // Then
        XCTAssertFalse(sut.isLoading)
    }

    func testLoadDetail_callsUseCaseWithCorrectSymbol() async throws {
        // Given
        mockUseCase.stubbedDetail = makeStockDetail("AAPL")

        // When
        await sut.loadDetail()

        // Then
        XCTAssertEqual(mockUseCase.executeCallCount, 1)
        XCTAssertEqual(mockUseCase.lastSymbol, "AAPL")
    }

    func testLoadDetail_success_clearsError() async throws {
        // Given
        mockUseCase.errorToThrow = PresentationTestError.forced
        await sut.loadDetail()
        XCTAssertNotNil(sut.errorMessage)

        // When
        mockUseCase.errorToThrow = nil
        mockUseCase.stubbedDetail = makeStockDetail("AAPL")
        await sut.loadDetail()

        // Then
        XCTAssertNil(sut.errorMessage)
    }

    // MARK: - isPositiveChange

    func testStockDetail_positiveChange() async throws {
        // Given
        mockUseCase.stubbedDetail = makeStockDetail("AAPL", change: 2.5)

        // When
        await sut.loadDetail()

        // Then
        XCTAssertEqual(sut.stockDetail?.isPositiveChange, true)
    }

    func testStockDetail_negativeChange() async throws {
        // Given
        mockUseCase.stubbedDetail = makeStockDetail("AAPL", change: -3.0)

        // When
        await sut.loadDetail()

        // Then
        XCTAssertEqual(sut.stockDetail?.isPositiveChange, false)
    }

    func testStockDetail_zeroChange_treatedAsPositive() async throws {
        // Given
        mockUseCase.stubbedDetail = makeStockDetail("AAPL", change: 0)

        // When
        await sut.loadDetail()

        // Then
        XCTAssertEqual(sut.stockDetail?.isPositiveChange, true)
    }

    // MARK: - Auto-refresh lifecycle

    func testOnAppear_triggersDetailLoad() async throws {
        // Given
        mockUseCase.stubbedDetail = makeStockDetail("AAPL")

        // When
        sut.onAppear()
        try await Task.sleep(for: .milliseconds(150))

        // Then
        XCTAssertNotNil(sut.stockDetail)
    }

    func testOnDisappear_cancelsRefresh() async throws {
        // Given
        mockUseCase.stubbedDetail = makeStockDetail("AAPL")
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

    private func makeStockDetail(_ symbol: String, change: Double = 1.0) -> StockDetail {
        StockDetail(symbol: symbol, shortName: "\(symbol) Inc.", longName: nil,
                    currency: "USD", exchangeName: "NASDAQ",
                    regularMarketPrice: 189.84, priceFormatted: "189.84",
                    regularMarketChange: change, changeFormatted: String(format: "%+.2f", change),
                    regularMarketChangePercent: change / 189.84 * 100,
                    changePercentFormatted: String(format: "%+.2f%%", change / 189.84 * 100),
                    regularMarketVolume: 52_000_000, volumeFormatted: "52M",
                    marketCap: 2_940_000_000_000, marketCapFormatted: "2.94T",
                    fiftyTwoWeekHigh: 199.62, fiftyTwoWeekHighFormatted: "199.62",
                    fiftyTwoWeekLow: 164.08, fiftyTwoWeekLowFormatted: "164.08",
                    averageVolume: 55_000_000, averageVolumeFormatted: "55M",
                    sector: "Technology", industry: "Consumer Electronics")
    }
}
