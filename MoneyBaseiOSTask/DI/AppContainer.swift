import Swinject
import Domain
import Data
import Presentation
import SwiftData
import Core

final class AppContainer {
    static let shared = AppContainer()

    private let container = Container()
    let modelContainer: ModelContainer
    let listViewModel: StockListViewModel

    private init() {
        APIConfig.configure(
            apiKey: GeneratedSecrets.rapidAPIKey,
            apiHost: GeneratedSecrets.rapidAPIHost
        )
        modelContainer = try! DataAssembly.makeModelContainer()
        let mc = modelContainer

        container.register(StockRepositoryProtocol.self) { _ in
            DataAssembly.makeStockRepository(modelContainer: mc)
        }.inObjectScope(.container)

        container.register(FetchMarketSummaryUseCaseProtocol.self) { r in
            FetchMarketSummaryUseCase(repository: r.resolve(StockRepositoryProtocol.self)!)
        }

        container.register(FetchStockDetailUseCaseProtocol.self) { r in
            FetchStockDetailUseCase(repository: r.resolve(StockRepositoryProtocol.self)!)
        }

        listViewModel = StockListViewModel(
            fetchMarketSummaryUseCase: container.resolve(FetchMarketSummaryUseCaseProtocol.self)!
        )
    }

    func makeDetailViewModel(symbol: String) -> StockDetailViewModel {
        StockDetailViewModel(
            fetchStockDetailUseCase: container.resolve(FetchStockDetailUseCaseProtocol.self)!,
            symbol: symbol
        )
    }
}
