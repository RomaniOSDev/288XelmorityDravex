import SwiftUI

struct DestinationTimelineView: View {
    @EnvironmentObject private var store: AppDataStore
    let destinationId: UUID

    @State private var showAdd = false
    @State private var title = ""
    @State private var detail = ""
    @State private var date = Date()
    @State private var kind: TimelineKind = .flight

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                AccentButtonImage(title: "Add Timeline Item") {
                    showAdd = true
                }

                let items = store.timeline(for: destinationId)
                if items.isEmpty {
                    SoftCard {
                        Text("Build your day-by-day plan: flights, hotels, and activities.")
                            .font(.subheadline)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    ForEach(items) { item in
                        SoftCard {
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: item.kind.icon)
                                    .foregroundStyle(Color("AppPrimary"))
                                    .frame(width: 28)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.title)
                                        .font(.headline)
                                        .foregroundStyle(Color("AppTextPrimary"))
                                        .lineLimit(2)
                                    Text(item.kind.title)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(Color("AppAccent"))
                                    Text(dateFormatter.string(from: item.date))
                                        .font(.caption)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                    if !item.detail.isEmpty {
                                        Text(item.detail)
                                            .font(.subheadline)
                                            .foregroundStyle(Color("AppTextSecondary"))
                                    }
                                }
                                Spacer(minLength: 0)
                            }
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                store.deleteTimelineItem(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 24)
        }
        .navigationTitle("Timeline")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color("AppSurface"), for: .navigationBar)
        .screenBackground()
        .sheet(isPresented: $showAdd) {
            NavigationStack {
                Form {
                    TextField("Title", text: $title)
                    TextField("Details", text: $detail, axis: .vertical)
                        .lineLimit(2...4)
                    Picker("Type", selection: $kind) {
                        ForEach(TimelineKind.allCases) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    DatePicker("When", selection: $date)
                }
                .scrollContentBackground(.hidden)
                .screenBackground()
                .navigationTitle("Add Item")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showAdd = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") {
                            store.addTimelineItem(
                                destinationId: destinationId,
                                title: title,
                                detail: detail,
                                date: date,
                                kind: kind
                            )
                            title = ""
                            detail = ""
                            showAdd = false
                        }
                    }
                }
            }
            .preferredColorScheme(store.appearance.preferredColorScheme)
        }
    }
}
