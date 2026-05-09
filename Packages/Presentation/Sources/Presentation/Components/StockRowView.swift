import SwiftUI
import Domain

public struct StockRowView: View {
    let stock: Stock

    public init(stock: Stock) {
        self.stock = stock
    }

    public var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(stock.symbol)
                    .font(.headline)
                Text(stock.shortName)
                    .font(.subheadline).foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(stock.priceFormatted)
                    .font(.headline)
                HStack(spacing: 4) {
                    Text(stock.changeFormatted)
                    Text("(\(stock.changePercentFormatted))")
                }
                .font(.caption)
                .foregroundStyle(stock.isPositiveChange ? .green : .red)
            }
        }
        .padding(.vertical, 4)
    }
}
