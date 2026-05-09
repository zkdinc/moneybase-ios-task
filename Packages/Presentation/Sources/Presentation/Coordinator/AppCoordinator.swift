import SwiftUI
import Observation
import Domain

@MainActor
@Observable
public final class AppCoordinator {
    public var navigationPath = NavigationPath()
    public let listViewModel: StockListViewModel
    private let detailViewModelFactory: (String) -> StockDetailViewModel

    public init(
        listViewModel: StockListViewModel,
        detailViewModelFactory: @escaping (String) -> StockDetailViewModel
    ) {
        self.listViewModel = listViewModel
        self.detailViewModelFactory = detailViewModelFactory
    }

    public func navigate(to route: AppRoute) {
        navigationPath.append(route)
    }

    public func pop() {
        navigationPath.removeLast()
    }

    public func popToRoot() {
        navigationPath.removeLast(navigationPath.count)
    }

    public func makeDetailViewModel(for symbol: String) -> StockDetailViewModel {
        detailViewModelFactory(symbol)
    }
}
