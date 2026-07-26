import SwiftUI

struct QuickNotesView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showAdd = false
    @State private var title = ""
    @State private var detail = ""
    @State private var pinned = true

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                AccentButtonImage(title: "Add Quick Note") {
                    showAdd = true
                }

                if store.sortedQuickNotes.isEmpty {
                    SoftCard {
                        Text("Pin visa info, booking codes, gate numbers, and other travel essentials.")
                            .font(.subheadline)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    ForEach(store.sortedQuickNotes) { note in
                        SoftCard {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    if note.isPinned {
                                        Image(systemName: "pin.fill")
                                            .font(.caption)
                                            .foregroundStyle(Color("AppPrimary"))
                                    }
                                    Text(note.title)
                                        .font(.headline)
                                        .foregroundStyle(Color("AppTextPrimary"))
                                        .lineLimit(2)
                                    Spacer()
                                }
                                if !note.detail.isEmpty {
                                    Text(note.detail)
                                        .font(.subheadline)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .contextMenu {
                            Button {
                                store.togglePinQuickNote(note)
                            } label: {
                                Label(note.isPinned ? "Unpin" : "Pin", systemImage: note.isPinned ? "pin.slash" : "pin")
                            }
                            Button(role: .destructive) {
                                store.deleteQuickNote(note)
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
        .navigationTitle("Quick Notes")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color("AppSurface"), for: .navigationBar)
        .screenBackground()
        .sheet(isPresented: $showAdd) {
            NavigationStack {
                Form {
                    TextField("Title", text: $title)
                    TextField("Details", text: $detail, axis: .vertical)
                        .lineLimit(3...6)
                    Toggle("Pin note", isOn: $pinned)
                }
                .scrollContentBackground(.hidden)
                .screenBackground()
                .navigationTitle("New Note")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showAdd = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            store.addQuickNote(title: title, detail: detail, pinned: pinned)
                            title = ""
                            detail = ""
                            pinned = true
                            showAdd = false
                        }
                    }
                }
            }
            .preferredColorScheme(store.appearance.preferredColorScheme)
        }
    }
}
