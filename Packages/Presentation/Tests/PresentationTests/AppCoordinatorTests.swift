import XCTest
import Domain
@testable import Presentation

@MainActor
final class AppCoordinatorTests: XCTestCase {
    private var mockListUseCase: MockFetchMarketSummaryUseCase!
    private var mockDetailUseCase: MockFetchStockDetailUseCase!
    private var listViewModel: StockListViewModel!
    private var sut: AppCoordinator!

    override func setUp() {
        super.setUp()
        mockListUseCase = MockFetchMarketSummaryUseCase()
        mockDetailUseCase = MockFetchStockDetailUseCase()
        listViewModel = StockListViewModel(fetchMarketSummaryUseCase: mockListUseCase)
        sut = AppCoordinator(
            listViewModel: listViewModel,
            detailViewModelFactory: { [unowned self] symbol in
                StockDetailViewModel(fetchStockDetailUseCase: self.mockDetailUseCase, symbol: symbol)
            }
        )
    }

    override func tearDown() {
        sut = nil
        listViewModel.stopAutoRefresh()
        listViewModel = nil
        mockListUseCase = nil
        mockDetailUseCase = nil
        super.tearDown()
    }

    func test_initialNavigationPath_isEmpty() {
        // Given / When
        // sut created in setUp with no navigation performed

        // Then
        XCTAssertTrue(sut.navigationPath.isEmpty)
    }

    func test_navigate_appendsRoute() {
        // Given
        // empty path from setUp

        // When
        sut.navigate(to: .stockDetail(symbol: "AAPL"))

        // Then
        XCTAssertEqual(sut.navigationPath.count, 1)
    }

    func test_navigate_multipleRoutes_accumulatesCount() {
        // Given
        // empty path from setUp

        // When
        sut.navigate(to: .stockDetail(symbol: "AAPL"))
        sut.navigate(to: .stockDetail(symbol: "TSLA"))

        // Then
        XCTAssertEqual(sut.navigationPath.count, 2)
    }

    func test_pop_removesOneRoute() {
        // Given
        sut.navigate(to: .stockDetail(symbol: "AAPL"))
        sut.navigate(to: .stockDetail(symbol: "TSLA"))

        // When
        sut.pop()

        // Then
        XCTAssertEqual(sut.navigationPath.count, 1)
    }

    func test_popToRoot_clearsAll() {
        // Given
        sut.navigate(to: .stockDetail(symbol: "AAPL"))
        sut.navigate(to: .stockDetail(symbol: "TSLA"))
        sut.navigate(to: .stockDetail(symbol: "MSFT"))

        // When
        sut.popToRoot()

        // Then
        XCTAssertTrue(sut.navigationPath.isEmpty)
    }

    func test_makeDetailViewModel_returnsViewModelWithCorrectSymbol() {
        // Given / When
        let vm = sut.makeDetailViewModel(for: "AAPL")

        // Then
        XCTAssertEqual(vm.symbol, "AAPL")
    }

    func test_listViewModel_isExpectedInstance() {
        // Given / When
        // listViewModel injected in setUp

        // Then
        XCTAssertIdentical(sut.listViewModel, listViewModel)
    }
}
