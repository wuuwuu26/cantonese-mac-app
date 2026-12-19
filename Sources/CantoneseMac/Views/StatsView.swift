import SwiftUI
import SwiftData
import CantoneseCore

/// A read-only overview of learning progress.
///
/// Reads ``WordProgress`` records from the SwiftData context injected by the
/// app root. Shows the three-state mastery distribution as bars, the total
/// number of words studied, and a simple, honest "学习天数" computed as the
/// number of distinct calendar days found in `lastReviewed`.
struct StatsView: View {
    @Query private var progress: [WordProgress]

    private var knownCount: Int { progress.filter { $0.mastery == 2 }.count }
    private var fuzzyCount: Int { progress.filter { $0.mastery == 1 }.count }
    private var unknownCount: Int { progress.filter { $0.mastery == 0 }.count }

    private var studiedDayCount: Int {
        let calendar = Calendar.current
        let days = progress.compactMap { $0.lastReviewed }.map { calendar.startOfDay(for: $0) }
        return Set(days).count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                summaryCards

                VStack(alignment: .leading, spacing: 16) {
                    Text("掌握度分布")
                        .font(.title2.weight(.semibold))

                    masteryBar(title: "认识", count: knownCount, color: .green)
                    masteryBar(title: "模糊", count: fuzzyCount, color: .orange)
                    masteryBar(title: "不认识", count: unknownCount, color: .red)
                }
            }
            .padding()
        }
        .navigationTitle("统计")
    }

    private var summaryCards: some View {
        HStack(spacing: 16) {
            statCard(title: "已学单词", value: "\(progress.count)", systemImage: "book.fill")
            statCard(title: "学习天数", value: "\(studiedDayCount)", systemImage: "calendar")
        }
    }

    private func statCard(title: String, value: String, systemImage: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: systemImage)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 34, weight: .semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
    }

    private func masteryBar(title: String, count: Int, color: Color) -> some View {
        let total = max(progress.count, 1)
        let fraction = Double(count) / Double(total)
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text("\(count)")
                    .foregroundStyle(.secondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(.quaternary.opacity(0.4))
                    Capsule()
                        .fill(color)
                        .frame(width: geo.size.width * fraction)
                }
            }
            .frame(height: 14)
        }
    }
}
