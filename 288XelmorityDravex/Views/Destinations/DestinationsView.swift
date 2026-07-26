import SwiftUI

enum DestinationFilter: String, CaseIterable, Identifiable {
    case all
    case planned
    case visited

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .planned: return "Planned"
        case .visited: return "Visited"
        }
    }
}

struct DestinationsView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var showEditor = false
    @State private var editing: Destination?
    @State private var pulseId: UUID?
    @State private var searchText = ""
    @State private var filter: DestinationFilter = .all

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }()

    private var filteredDestinations: [Destination] {
        store.destinations.filter { destination in
            switch filter {
            case .all: break
            case .planned: if destination.isVisited { return false }
            case .visited: if !destination.isVisited { return false }
            }
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return true }
            return destination.name.localizedCaseInsensitiveContains(query)
                || destination.country.localizedCaseInsensitiveContains(query)
        }
        .sorted { $0.plannedDate < $1.plannedDate }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.destinations.isEmpty {
                    emptyState
                } else {
                    List {
                        if let upcoming = store.upcomingDestination {
                            Section {
                                countdownCard(upcoming)
                                    .listRowBackground(Color.clear)
                                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 4, trailing: 16))
                                    .listRowSeparator(.hidden)
                            }
                        }

                        Section {
                            filterBar
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .listRowSeparator(.hidden)
                        }

                        Section {
                            BannerImageCard(height: 110)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                .listRowSeparator(.hidden)
                        }

                        if filteredDestinations.isEmpty {
                            Text("No destinations match your search.")
                                .font(.subheadline)
                                .foregroundStyle(Color("AppTextSecondary"))
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        } else {
                            ForEach(filteredDestinations) { destination in
                                NavigationLink {
                                    DestinationDetailView(destinationId: destination.id)
                                } label: {
                                    destinationRow(destination)
                                }
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                .listRowSeparator(.hidden)
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        store.deleteDestination(destination)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    Button {
                                        editing = destination
                                        showEditor = true
                                    } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                    .tint(Color("AppAccent"))
                                    if !destination.isVisited {
                                        Button {
                                            store.markVisited(destination)
                                        } label: {
                                            Label("Visited", systemImage: "checkmark.circle")
                                        }
                                        .tint(Color("AppPrimary"))
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .searchable(text: $searchText, prompt: "Search city or country")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottomTrailing) {
                if !store.destinations.isEmpty {
                    Button {
                        HapticService.light()
                        editing = nil
                        showEditor = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color.white)
                            .frame(width: 56, height: 56)
                            .background(
                                LinearGradient(
                                    colors: [Color("AppPrimary"), Color("AppAccent")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Circle())
                            .shadow(color: Color("AppPrimary").opacity(0.5), radius: 12, y: 6)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("My Destinations")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        HapticService.light()
                        editing = nil
                        showEditor = true
                    } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(Color("AppPrimary"))
                    }
                    .frame(minWidth: 44, minHeight: 44)
                }
            }
            .toolbarBackground(Color("AppSurface"), for: .navigationBar)
            .toolbarColorScheme(colorScheme == .dark ? .dark : .light, for: .navigationBar)
            .screenBackground()
            .sheet(isPresented: $showEditor) {
                DestinationEditorSheet(destination: editing) { name, country, date, notes in
                    if var existing = editing {
                        existing.name = name
                        existing.country = country
                        existing.plannedDate = date
                        existing.notes = notes
                        store.updateDestination(existing)
                    } else {
                        if let created = store.addDestination(name: name, country: country, plannedDate: date, notes: notes) {
                            withAnimation(.easeInOut(duration: 0.4)) { pulseId = created.id }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                                pulseId = nil
                            }
                        }
                    }
                }
            }
        }
    }

    private var filterBar: some View {
        Picker("Filter", selection: $filter) {
            ForEach(DestinationFilter.allCases) { item in
                Text(item.title).tag(item)
            }
        }
        .pickerStyle(.segmented)
        .onChange(of: filter) { _ in
            HapticService.light()
        }
    }

    private func countdownCard(_ destination: Destination) -> some View {
        let days = daysUntil(destination.plannedDate)
        return SoftCard {
            HStack(spacing: 12) {
                Image(systemName: "timer")
                    .font(.title2)
                    .foregroundStyle(Color("AppPrimary"))
                VStack(alignment: .leading, spacing: 4) {
                    Text("Next Trip")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color("AppTextSecondary"))
                    Text(destination.name)
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(1)
                    Text(days == 0 ? "Departing today" : "In \(days) day\(days == 1 ? "" : "s") · \(destination.country)")
                        .font(.caption)
                        .foregroundStyle(Color("AppAccent"))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image(systemName: "airplane.circle")
                .font(.system(size: 64))
                .foregroundStyle(Color("AppPrimary"))
                .shadow(color: Color("AppPrimary").opacity(0.45), radius: 14)
            Text("Explore Your Dreams")
                .font(.title2.weight(.bold))
                .foregroundStyle(Color("AppTextPrimary").opacity(0.85))
            Text("Tap + to add your first dream destination!")
                .font(.subheadline)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            BannerImageCard(height: 100)
                .padding(.horizontal, 28)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func destinationRow(_ destination: Destination) -> some View {
        SoftCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(destination.name)
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 8)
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
                    .lineLimit(1)
                Text(dateFormatter.string(from: destination.plannedDate))
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                if !destination.notes.isEmpty {
                    Text(destination.notes)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scaleEffect(pulseId == destination.id ? 1.03 : 1)
        .animation(.easeInOut(duration: 0.35), value: pulseId)
    }

    private func daysUntil(_ date: Date) -> Int {
        let start = Calendar.current.startOfDay(for: Date())
        let target = Calendar.current.startOfDay(for: date)
        return max(Calendar.current.dateComponents([.day], from: start, to: target).day ?? 0, 0)
    }
}

struct DestinationEditorSheet: View {
    @EnvironmentObject private var store: AppDataStore
    let destination: Destination?
    var onSave: (String, String, Date, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var country = ""
    @State private var plannedDate = Date()
    @State private var notes = ""
    @State private var shakeName = 0
    @State private var shakeCountry = 0
    @State private var showError = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Enter name", text: $name)
                        .modifier(ShakeEffect(animatableData: CGFloat(shakeName)))
                    TextField("Enter country", text: $country)
                        .modifier(ShakeEffect(animatableData: CGFloat(shakeCountry)))
                    DatePicker("Planned Date", selection: $plannedDate, displayedComponents: .date)
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                if showError {
                    Text("Please enter a destination name and country.")
                        .font(.caption)
                        .foregroundStyle(Color.red.opacity(0.9))
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(destination == nil ? "Add Destination" : "Edit Destination")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        HapticService.light()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                }
            }
            .onAppear {
                if let destination {
                    name = destination.name
                    country = destination.country
                    plannedDate = destination.plannedDate
                    notes = destination.notes
                }
            }
        }
        .preferredColorScheme(store.appearance.preferredColorScheme)
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCountry = country.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedName.isEmpty || trimmedCountry.isEmpty {
            showError = true
            HapticService.warning()
            withAnimation { shakeName += 1; shakeCountry += 1 }
            return
        }
        onSave(trimmedName, trimmedCountry, plannedDate, notes)
        dismiss()
    }
}
