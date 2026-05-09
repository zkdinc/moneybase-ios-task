import SwiftUI
import Presentation

@main
struct MoneyBaseiOSTaskApp: App {
    @State private var coordinator = AppCoordinator(
        listViewModel: AppContainer.shared.listViewModel,
        detailViewModelFactory: AppContainer.shared.makeDetailViewModel(symbol:)
    )

    var body: some Scene {
        WindowGroup {
            CoordinatorView(coordinator: coordinator)
        }
    }
}
