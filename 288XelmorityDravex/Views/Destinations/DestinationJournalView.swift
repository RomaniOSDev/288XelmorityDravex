import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct DestinationJournalView: View {
    @EnvironmentObject private var store: AppDataStore
    let destinationId: UUID

    @State private var pickerItem: PhotosPickerItem?
    @State private var noteDraft = ""
    @State private var editingPhoto: JournalPhoto?

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                SoftCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Add Photo")
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))
                        TextField("Short note (optional)", text: $noteDraft)
                        PhotosPicker(selection: $pickerItem, matching: .images) {
                            Label("Choose from Library", systemImage: "photo.badge.plus")
                                .font(.headline)
                                .foregroundStyle(Color.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(Color("AppPrimary").opacity(0.95))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                let photos = store.photos(for: destinationId)
                if photos.isEmpty {
                    SoftCard {
                        Text("Capture moments from this trip and keep short notes with each photo.")
                            .font(.subheadline)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(photos) { photo in
                            SoftCard {
                                VStack(alignment: .leading, spacing: 8) {
                                    if let image = PhotoStorageService.loadImage(fileName: photo.fileName) {
                                        Image(uiImage: image)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(height: 110)
                                            .clipped()
                                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    }
                                    Text(photo.note.isEmpty ? "No note" : photo.note)
                                        .font(.caption)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                        .lineLimit(2)
                                }
                            }
                            .contextMenu {
                                Button {
                                    editingPhoto = photo
                                    noteDraft = photo.note
                                } label: {
                                    Label("Edit Note", systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    store.deleteJournalPhoto(photo)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 24)
        }
        .navigationTitle("Journal")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color("AppSurface"), for: .navigationBar)
        .screenBackground()
        .onChange(of: pickerItem) { item in
            guard let item else { return }
            Task {
                if let transfer = try? await item.loadTransferable(type: JournalImageTransfer.self) {
                    await MainActor.run {
                        store.addJournalPhoto(destinationId: destinationId, imageData: transfer.data, note: noteDraft)
                        noteDraft = ""
                        pickerItem = nil
                    }
                }
            }
        }
        .alert("Edit Note", isPresented: Binding(
            get: { editingPhoto != nil },
            set: { if !$0 { editingPhoto = nil } }
        )) {
            TextField("Note", text: $noteDraft)
            Button("Save") {
                if let editingPhoto {
                    store.updateJournalNote(photoId: editingPhoto.id, note: noteDraft)
                }
                editingPhoto = nil
            }
            Button("Cancel", role: .cancel) {
                editingPhoto = nil
            }
        }
    }
}

private struct JournalImageTransfer: Transferable {
    let data: Data

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(importedContentType: .image) { data in
            JournalImageTransfer(data: data)
        }
    }
}
