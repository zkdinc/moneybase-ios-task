import SwiftUI
import Domain

public struct StockDetailView: View {
    let viewModel: StockDetailViewModel

    public init(viewModel: StockDetailViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Loading…")
            } else if let error = viewModel.errorMessage {
                VStack(spacing: 12) {
                    Text("Failed to load").font(.headline)
                    Text(error).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }
                .padding()
            } else if let detail = viewModel.stockDetail {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        priceHeader(detail)
                        Divider()
                        statsGrid(detail)
                    }
                    .padding()
                }
            }
        }
        .navigationTitle(viewModel.symbol)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
        .onAppear { viewModel.onAppear() }
        .onDisappear { viewModel.onDisappear() }
    }

    private func priceHeader(_ detail: StockDetail) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(detail.shortName)
                .font(.title2).bold()
            Text(detail.exchangeName)
                .font(.caption).foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(detail.priceFormatted)
                    .font(.largeTitle).bold()
                Text(detail.changeFormatted)
                    .font(.title3)
                    .foregroundStyle(detail.isPositiveChange ? .green : .red)
                Text("(\(detail.changePercentFormatted))")
                    .font(.title3)
                    .foregroundStyle(detail.isPositiveChange ? .green : .red)
            }
        }
    }

    private func statsGrid(_ detail: StockDetail) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            if let vol = detail.volumeFormatted {
                statCell(title: "Volume", value: vol)
            }
            if let avgVol = detail.averageVolumeFormatted {
                statCell(title: "Avg Volume", value: avgVol)
            }
            if let cap = detail.marketCapFormatted {
                statCell(title: "Market Cap", value: cap)
            }
            if let high = detail.fiftyTwoWeekHighFormatted {
                statCell(title: "52W High", value: high)
            }
            if let low = detail.fiftyTwoWeekLowFormatted {
                statCell(title: "52W Low", value: low)
            }
            if let sector = detail.sector {
                statCell(title: "Sector", value: sector)
            }
            if let industry = detail.industry {
                statCell(title: "Industry", value: industry)
            }
        }
    }

    private func statCell(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption).foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline).bold()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
    }
}
