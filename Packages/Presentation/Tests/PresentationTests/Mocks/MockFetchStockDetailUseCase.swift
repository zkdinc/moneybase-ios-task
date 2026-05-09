import Domain

final class MockFetchStockDetailUseCase: FetchStockDetailUseCaseProtocol {
    var stubbedDetail: StockDetail?
    var errorToThrow: Error?
    private(set) var executeCallCount = 0
    private(set) var lastSymbol: String?

    func execute(symbol: String) async throws -> StockDetail {
        executeCallCount += 1
        lastSymbol = symbol
        if let error = errorToThrow { throw error }
        guard let detail = stubbedDetail else { throw PresentationTestError.forced }
        return detail
    }
}
