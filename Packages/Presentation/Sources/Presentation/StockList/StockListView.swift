import SwiftUI
import Domain

public struct StockListView: View {
    @Bindable var viewModel: StockListViewModel
    let coordinator: AppCoordinator

    public init(viewModel: StockListViewModel, coordinator: AppCoordinator) {
        self.viewModel = viewModel
        self.coordinator = coordinator
    }

    public var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Loading markets…")
            } else if let error = viewModel.errorMessage {
                VStack(spacing: 12) {
                    Text("Failed to load").font(.headline)
                    Text(error).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }
                .padding()
            } else {
                List(viewModel.filteredStocks) { stock in
                    Button {
                        coordinator.navigate(to: .stockDetail(symbol: stock.symbol))
                    } label: {
                        StockRowView(stock: stock)
                    }
                    .buttonStyle(.plain)
                }
                .listStyle(.plain)
            }
        }
        .searchable(text: $viewModel.searchText, prompt: "Search stocks")
        .navigationTitle("Markets")
        .onAppear { viewModel.onAppear() }
        .onDisappear { viewModel.onDisappear() }
    }
}
