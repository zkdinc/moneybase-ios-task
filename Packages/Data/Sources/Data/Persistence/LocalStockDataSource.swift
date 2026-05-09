import SwiftData
import Domain

@ModelActor
actor LocalStockDataSource {

    func fetchStocks() -> [Stock] {
        let descriptor = FetchDescriptor<StockPersistentModel>()
        return (try? modelContext.fetch(descriptor))?.map { $0.toDomain() } ?? []
    }

    func saveStocks(_ stocks: [Stock]) {
        let descriptor = FetchDescriptor<StockPersistentModel>()
        if let existing = try? modelContext.fetch(descriptor) {
            existing.forEach { modelContext.delete($0) }
        }
        stocks.forEach { modelContext.insert(StockPersistentModel(from: $0)) }
        try? modelContext.save()
    }

    func fetchStockDetail(symbol: String) -> StockDetail? {
        let descriptor = FetchDescriptor<StockDetailPersistentModel>()
        return (try? modelContext.fetch(descriptor))?
            .first { $0.symbol == symbol }?
            .toDomain()
    }

    func saveStockDetail(_ detail: StockDetail) {
        let descriptor = FetchDescriptor<StockDetailPersistentModel>()
        if let existing = (try? modelContext.fetch(descriptor))?.first(where: { $0.symbol == detail.symbol }) {
            existing.update(from: detail)
        } else {
            modelContext.insert(StockDetailPersistentModel(from: detail))
        }
        try? modelContext.save()
    }
}
