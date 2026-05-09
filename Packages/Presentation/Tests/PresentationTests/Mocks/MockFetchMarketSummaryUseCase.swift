import Domain

final class MockFetchMarketSummaryUseCase: FetchMarketSummaryUseCaseProtocol {
    var stubbedResult: [Stock] = []
    var errorToThrow: Error?
    private(set) var executeCallCount = 0

    func execute() async throws -> [Stock] {
        executeCallCount += 1
        if let error = errorToThrow { throw error }
        return stubbedResult
    }
}

enum PresentationTestError: Error { case forced }
