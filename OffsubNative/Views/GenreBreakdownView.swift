import SwiftUI
import Charts

struct GenreBreakdownView: View {
    let genreTotals: [GenreTotal]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ジャンル別内訳")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            Chart {
                ForEach(genreTotals) { total in
                    BarMark(
                        x: .value("金額", total.total),
                        y: .value("ジャンル", total.genre)
                    )
                    .foregroundStyle(by: .value("ジャンル", total.genre))
                }
            }
            .chartLegend(.hidden)
            .frame(height: CGFloat(genreTotals.count * 44))

            VStack(spacing: 12) {
                ForEach(genreTotals) { total in
                    HStack {
                        Text(total.genre)
                            .font(.subheadline)
                        Spacer()
                        Text(total.total.yenString)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

