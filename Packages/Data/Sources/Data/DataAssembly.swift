import Foundation
import Domain
import SwiftData

public enum DataAssembly {
    public static func makeModelContainer() throws -> ModelContainer {
        let schema = Schema([StockPersistentModel.self, StockDetailPersistentModel.self])
        return try ModelContainer(for: schema)
    }

    public static func makeStockRepository(
        modelContainer: ModelContainer,
        session: URLSession = .shared
    ) -> any StockRepositoryProtocol {
        StockRepository(
            dataSource: YahooFinanceDataSource(session: session),
            localDataSource: LocalStockDataSource(modelContainer: modelContainer)
        )
    }
}
