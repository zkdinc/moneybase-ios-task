public protocol FetchStockDetailUseCaseProtocol {
    func execute(symbol: String) async throws -> StockDetail
}

public final class FetchStockDetailUseCase: FetchStockDetailUseCaseProtocol {
    private let repository: StockRepositoryProtocol

    public init(repository: StockRepositoryProtocol) {
        self.repository = repository
    }

    public func execute(symbol: String) async throws -> StockDetail {
        try await repository.fetchStockDetail(symbol: symbol)
    }
}
