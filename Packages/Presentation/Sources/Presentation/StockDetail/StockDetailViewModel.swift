import Foundation
import Observation
import Domain

@MainActor
@Observable
public final class StockDetailViewModel {
    public private(set) var stockDetail: StockDetail?
    public private(set) var isLoading = false
    public private(set) var errorMessage: String?

    public let symbol: String
    private let fetchStockDetailUseCase: FetchStockDetailUseCaseProtocol
    private var refreshTask: Task<Void, Never>?

    public init(fetchStockDetailUseCase: FetchStockDetailUseCaseProtocol, symbol: String) {
        self.fetchStockDetailUseCase = fetchStockDetailUseCase
        self.symbol = symbol
    }

    public func onAppear() {
        startAutoRefresh()
    }

    public func onDisappear() {
        stopAutoRefresh()
    }

    private func startAutoRefresh() {
        refreshTask = Task {
            while !Task.isCancelled {
                await loadDetail()
                try? await Task.sleep(for: .seconds(8))
            }
        }
    }

    private func stopAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = nil
    }

    public func loadDetail() async {
        if stockDetail == nil { isLoading = true }
        errorMessage = nil
        do {
            stockDetail = try await fetchStockDetailUseCase.execute(symbol: symbol)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
