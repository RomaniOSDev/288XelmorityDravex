import SwiftUI
import Charts

struct StatisticsView: View {
    @EnvironmentObject private var store: AppDataStore

    private var visitedCount: Int {
        store.destinations.filter(\.isVisited).count
    }

    private var plannedCount: Int {
        store.destinations.filter { !$0.isVisited }.count
    }

    private var packingCompletion: Double {
        let lists = store.packingLists
        guard !lists.isEmpty else { return 0 }
        let completed = lists.filter(\.isCompleted).count
        return Double(completed) / Double(lists.count)
    }

    private var activityData: [StatBarPoint] {
        [
            StatBarPoint(label: "Destinations", value: store.stats.destinationsAdded, color: Color("AppPrimary")),
            StatBarPoint(label: "Trips", value: store.stats.tripsCompleted, color: Color("AppAccent")),
            StatBarPoint(label: "Checklists", value: store.stats.checklistsCompleted, color: Color("AppPrimary").opacity(0.75)),
            StatBarPoint(label: "Conversions", value: store.stats.conversionsRun, color: Color("AppAccent").opacity(0.8)),
            StatBarPoint(label: "Phrases", value: store.stats.phrasesViewed, color: Color("AppPrimary").opacity(0.55))
        ]
    }

    private var unlockedCount: Int {
        AchievementKind.allCases.filter {
            store.unlockedAchievements.contains($0.rawValue) || $0.isUnlocked(stats: store.stats)
        }.count
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                summaryRow

                SoftCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Activity Overview")
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))
                        if activityData.allSatisfy({ $0.value == 0 }) {
                            emptyChartHint("Start traveling to see activity here")
                        } else {
                            Chart(activityData) { point in
                                BarMark(
                                    x: .value("Category", point.label),
                                    y: .value("Count", point.value)
                                )
                                .foregroundStyle(point.color)
                                .cornerRadius(6)
                            }
                            .chartYAxis {
                                AxisMarks(position: .leading) { _ in
                                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                        .foregroundStyle(Color("AppTextSecondary").opacity(0.25))
                                    AxisValueLabel()
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                            }
                            .chartXAxis {
                                AxisMarks { _ in
                                    AxisValueLabel()
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                            }
                            .frame(height: 200)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                SoftCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Destinations")
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))
                        if store.destinations.isEmpty {
                            emptyChartHint("Add destinations to see the split")
                        } else {
                            Chart {
                                BarMark(
                                    x: .value("Count", visitedCount),
                                    y: .value("Status", "Visited")
                                )
                                .foregroundStyle(Color("AppPrimary"))
                                .cornerRadius(6)
                                BarMark(
                                    x: .value("Count", plannedCount),
                                    y: .value("Status", "Planned")
                                )
                                .foregroundStyle(Color("AppAccent").opacity(0.75))
                                .cornerRadius(6)
                            }
                            .chartXAxis {
                                AxisMarks { _ in
                                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                        .foregroundStyle(Color("AppTextSecondary").opacity(0.25))
                                    AxisValueLabel()
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                            }
                            .chartYAxis {
                                AxisMarks { _ in
                                    AxisValueLabel()
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                            }
                            .frame(height: 120)
                            HStack(spacing: 16) {
                                legendDot("Visited", Color("AppPrimary"), visitedCount)
                                legendDot("Planned", Color("AppAccent").opacity(0.7), plannedCount)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                SoftCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Packing Progress")
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))
                        Chart {
                            BarMark(
                                x: .value("Progress", packingCompletion),
                                y: .value("Label", "Completed")
                            )
                            .foregroundStyle(Color("AppPrimary"))
                            .cornerRadius(8)
                        }
                        .chartXScale(domain: 0...1)
                        .chartXAxis {
                            AxisMarks(values: [0, 0.5, 1]) { value in
                                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                    .foregroundStyle(Color("AppTextSecondary").opacity(0.25))
                                AxisValueLabel {
                                    if let v = value.as(Double.self) {
                                        Text("\(Int(v * 100))%")
                                            .foregroundStyle(Color("AppTextSecondary"))
                                    }
                                }
                            }
                        }
                        .chartYAxis(.hidden)
                        .frame(height: 70)
                        Text("\(store.packingLists.filter(\.isCompleted).count) of \(store.packingLists.count) lists completed")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                SoftCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Achievements")
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))
                        ProgressView(value: Double(unlockedCount), total: Double(AchievementKind.allCases.count))
                            .tint(Color("AppAccent"))
                        Text("\(unlockedCount)/\(AchievementKind.allCases.count) unlocked · Streak \(store.stats.streakDays) days")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(16)
            .padding(.bottom, 24)
        }
        .navigationTitle("Statistics")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color("AppSurface"), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .screenBackground()
    }

    private var summaryRow: some View {
        SoftCard {
            HStack(spacing: 0) {
                summaryCell("Destinations", store.destinations.count)
                summaryCell("Trips", store.stats.tripsCompleted)
                summaryCell("Streak", store.stats.streakDays)
            }
        }
    }

    private func summaryCell(_ title: String, _ value: Int) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.title2.weight(.bold))
                .foregroundStyle(Color("AppPrimary"))
            Text(title)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    private func legendDot(_ title: String, _ color: Color, _ value: Int) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text("\(title) \(value)")
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))
        }
    }

    private func emptyChartHint(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(Color("AppTextSecondary"))
            .frame(maxWidth: .infinity, minHeight: 100, alignment: .center)
    }
}

private struct StatBarPoint: Identifiable {
    var id: String { label }
    let label: String
    let value: Int
    let color: Color
}
