public protocol FetchMarketSummaryUseCaseProtocol {
    func execute() async throws -> [Stock]
}

public final class FetchMarketSummaryUseCase: FetchMarketSummaryUseCaseProtocol {
    private let repository: StockRepositoryProtocol

    public init(repository: StockRepositoryProtocol) {
        self.repository = repository
    }

    public func execute() async throws -> [Stock] {
        try await repository.fetchMarketSummary()
    }
}
