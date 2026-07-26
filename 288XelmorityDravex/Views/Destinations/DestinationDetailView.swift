import SwiftUI

struct DestinationDetailView: View {
    @EnvironmentObject private var store: AppDataStore
    let destinationId: UUID

    private var destination: Destination? {
        store.destinations.first { $0.id == destinationId }
    }

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }()

    var body: some View {
        Group {
            if let destination {
                ScrollView {
                    VStack(spacing: 14) {
                        SoftCard {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(destination.name)
                                        .font(.title2.weight(.bold))
                                        .foregroundStyle(Color("AppTextPrimary"))
                                        .lineLimit(2)
                                        .minimumScaleFactor(0.8)
                                    Spacer()
                                    if destination.isVisited {
                                        Text("Visited")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(Color("AppPrimary"))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color("AppPrimary").opacity(0.18))
                                            .clipShape(Capsule())
                                    }
                                }
                                Text(destination.country)
                                    .font(.subheadline)
                                    .foregroundStyle(Color("AppAccent"))
                                Text(dateFormatter.string(from: destination.plannedDate))
                                    .font(.caption)
                                    .foregroundStyle(Color("AppTextSecondary"))
                                if !destination.notes.isEmpty {
                                    Text(destination.notes)
                                        .font(.subheadline)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                                if let countdown = countdownText(for: destination) {
                                    Text(countdown)
                                        .font(.headline.weight(.semibold))
                                        .foregroundStyle(Color("AppPrimary"))
                                        .padding(.top, 4)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        featureLink("Budget Tracker", "creditcard.fill", DestinationBudgetView(destinationId: destinationId))
                        featureLink("Trip Timeline", "list.bullet.rectangle", DestinationTimelineView(destinationId: destinationId))
                        featureLink("Photo Journal", "photo.on.rectangle", DestinationJournalView(destinationId: destinationId))
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            } else {
                Text("Destination not found")
                    .foregroundStyle(Color("AppTextSecondary"))
            }
        }
        .navigationTitle("Trip Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color("AppSurface"), for: .navigationBar)
        .screenBackground()
    }

    private func featureLink<V: View>(_ title: String, _ icon: String, _ destination: V) -> some View {
        NavigationLink {
            destination
        } label: {
            SoftCard {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .foregroundStyle(Color("AppPrimary"))
                        .frame(width: 28)
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func countdownText(for destination: Destination) -> String? {
        guard !destination.isVisited else { return nil }
        let start = Calendar.current.startOfDay(for: Date())
        let target = Calendar.current.startOfDay(for: destination.plannedDate)
        let days = Calendar.current.dateComponents([.day], from: start, to: target).day ?? 0
        if days > 0 { return "Departing in \(days) day\(days == 1 ? "" : "s")" }
        if days == 0 { return "Trip is today" }
        return nil
    }
}
