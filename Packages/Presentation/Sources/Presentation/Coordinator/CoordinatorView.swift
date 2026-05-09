import SwiftUI

public struct CoordinatorView: View {
    @Bindable var coordinator: AppCoordinator

    public init(coordinator: AppCoordinator) {
        self.coordinator = coordinator
    }

    public var body: some View {
        NavigationStack(path: $coordinator.navigationPath) {
            StockListView(viewModel: coordinator.listViewModel, coordinator: coordinator)
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .stockDetail(let symbol):
                        StockDetailView(viewModel: coordinator.makeDetailViewModel(for: symbol))
                    }
                }
        }
    }
}
