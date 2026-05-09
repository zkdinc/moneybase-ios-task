import Foundation
import Observation
import Domain

@MainActor
@Observable
public final class StockListViewModel {
    public private(set) var stocks: [Stock] = []
    public private(set) var isLoading = false
    public private(set) var errorMessage: String?
    public var searchText = ""

    public var filteredStocks: [Stock] {
        guard !searchText.isEmpty else { return stocks }
        return stocks.filter {
            $0.symbol.localizedCaseInsensitiveContains(searchText) ||
            $0.shortName.localizedCaseInsensitiveContains(searchText)
        }
    }

    private let fetchMarketSummaryUseCase: FetchMarketSummaryUseCaseProtocol
    private var refreshTask: Task<Void, Never>?

    public init(fetchMarketSummaryUseCase: FetchMarketSummaryUseCaseProtocol) {
        self.fetchMarketSummaryUseCase = fetchMarketSummaryUseCase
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
                await loadStocks()
                try? await Task.sleep(for: .seconds(8))
            }
        }
    }

    public func stopAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = nil
    }

    public func loadStocks() async {
        if stocks.isEmpty { isLoading = true }
        errorMessage = nil
        do {
            stocks = try await fetchMarketSummaryUseCase.execute()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
