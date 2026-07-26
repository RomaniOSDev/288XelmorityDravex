import SwiftUI

struct PackingManagerView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showCreate = false
    @State private var newTitle = ""
    @State private var selectedTemplate: PackingTemplate?
    @State private var shakeTitle = 0
    @State private var showTitleError = false

    var body: some View {
        Group {
            if store.packingLists.isEmpty {
                emptyState
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        AccentButtonImage(title: "Create New List") {
                            showCreate = true
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 4)

                        LazyVStack(spacing: 12) {
                            ForEach(store.packingLists) { list in
                                NavigationLink {
                                    PackingListDetailView(listId: list.id)
                                } label: {
                                    SoftCard {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 6) {
                                                Text(list.title)
                                                    .font(.headline)
                                                    .foregroundStyle(Color("AppTextPrimary"))
                                                    .lineLimit(1)
                                                    .minimumScaleFactor(0.8)
                                                Text("\(list.checkedCount)/\(list.totalCount) items")
                                                    .font(.caption)
                                                    .foregroundStyle(Color("AppTextSecondary"))
                                                if list.isCompleted {
                                                    Text("Completed")
                                                        .font(.caption.weight(.semibold))
                                                        .foregroundStyle(Color("AppPrimary"))
                                                }
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .foregroundStyle(Color("AppTextSecondary"))
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        store.deletePackingList(list)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(isPresented: $showCreate) {
            createSheet
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image(systemName: "suitcase.fill")
                .font(.system(size: 58))
                .foregroundStyle(Color("AppPrimary"))
                .shadow(color: Color("AppPrimary").opacity(0.45), radius: 14)
            Text("No lists created yet")
                .font(.headline)
                .foregroundStyle(Color("AppTextPrimary"))
            Text("Tap 'Create New List' to start your travel journey")
                .font(.subheadline)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            AccentButtonImage(title: "Create New List") {
                showCreate = true
            }
            .padding(.horizontal, 40)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var createSheet: some View {
        NavigationStack {
            Form {
                TextField("List title", text: $newTitle)
                    .modifier(ShakeEffect(animatableData: CGFloat(shakeTitle)))
                Section("Template") {
                    Button {
                        selectedTemplate = nil
                        HapticService.light()
                    } label: {
                        HStack {
                            Text("Blank list")
                                .foregroundStyle(Color("AppTextPrimary"))
                            Spacer()
                            if selectedTemplate == nil {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color("AppPrimary"))
                            }
                        }
                    }
                    ForEach(PackingTemplate.allCases) { template in
                        Button {
                            selectedTemplate = template
                            if newTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                newTitle = "\(template.title) Trip"
                            }
                            HapticService.light()
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: template.icon)
                                    .foregroundStyle(Color("AppPrimary"))
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(template.title)
                                        .foregroundStyle(Color("AppTextPrimary"))
                                    Text("\(template.items.count) items")
                                        .font(.caption)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                                Spacer()
                                if selectedTemplate == template {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Color("AppPrimary"))
                                }
                            }
                        }
                    }
                }
                if showTitleError {
                    Text("Please enter a list title.")
                        .font(.caption)
                        .foregroundStyle(Color.red.opacity(0.9))
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle("New Packing List")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        HapticService.light()
                        showCreate = false
                        newTitle = ""
                        selectedTemplate = nil
                        showTitleError = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        let trimmed = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else {
                            showTitleError = true
                            HapticService.warning()
                            withAnimation { shakeTitle += 1 }
                            return
                        }
                        _ = store.createPackingList(title: trimmed, template: selectedTemplate)
                        newTitle = ""
                        selectedTemplate = nil
                        showTitleError = false
                        showCreate = false
                    }
                }
            }
        }
        .preferredColorScheme(store.appearance.preferredColorScheme)
    }
}

struct PackingListDetailView: View {
    @EnvironmentObject private var store: AppDataStore
    let listId: UUID
    @State private var showAddItem = false
    @State private var itemName = ""
    @State private var shakeItem = 0
    @State private var showItemError = false

    private var list: PackingList? {
        store.packingLists.first { $0.id == listId }
    }

    var body: some View {
        Group {
            if let list {
                VStack(spacing: 0) {
                    if list.items.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "checklist")
                                .font(.system(size: 44))
                                .foregroundStyle(Color("AppTextSecondary"))
                            Text("No items yet")
                                .font(.subheadline)
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        List {
                            ForEach(list.items) { item in
                                Button {
                                    store.togglePackingItem(listId: listId, itemId: item.id)
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                                            .foregroundStyle(item.isChecked ? Color("AppPrimary") : Color("AppTextSecondary"))
                                            .font(.title3)
                                        Text(item.name)
                                            .foregroundStyle(Color("AppTextPrimary"))
                                            .strikethrough(item.isChecked)
                                            .lineLimit(2)
                                            .minimumScaleFactor(0.8)
                                        Spacer()
                                    }
                                    .frame(minHeight: 44)
                                }
                                .listRowBackground(Color("AppSurface").opacity(0.55))
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        store.deletePackingItem(listId: listId, itemId: item.id)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                            .onMove { source, destination in
                                store.movePackingItem(listId: listId, from: source, to: destination)
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .environment(\.editMode, .constant(.active))
                    }

                    AccentButtonImage(title: "Add Item") {
                        showAddItem = true
                    }
                    .padding(16)
                }
            } else {
                Text("List not found")
                    .foregroundStyle(Color("AppTextSecondary"))
            }
        }
        .navigationTitle(list?.title ?? "Packing List")
        .navigationBarTitleDisplayMode(.inline)
        .screenBackground()
        .sheet(isPresented: $showAddItem) {
            NavigationStack {
                Form {
                    TextField("Item name", text: $itemName)
                        .modifier(ShakeEffect(animatableData: CGFloat(shakeItem)))
                    if showItemError {
                        Text("Please enter an item name.")
                            .font(.caption)
                            .foregroundStyle(Color.red.opacity(0.9))
                    }
                }
                .scrollContentBackground(.hidden)
                .screenBackground()
                .navigationTitle("Add Item")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            HapticService.light()
                            showAddItem = false
                            itemName = ""
                            showItemError = false
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") {
                            let trimmed = itemName.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty else {
                                showItemError = true
                                HapticService.warning()
                                withAnimation { shakeItem += 1 }
                                return
                            }
                            store.addPackingItem(listId: listId, name: trimmed)
                            itemName = ""
                            showItemError = false
                            showAddItem = false
                        }
                    }
                }
            }
            .preferredColorScheme(store.appearance.preferredColorScheme)
        }
    }
}
