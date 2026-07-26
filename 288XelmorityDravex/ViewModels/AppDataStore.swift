import Foundation
import SwiftUI
import Combine

final class AppDataStore: ObservableObject {
    static let shared = AppDataStore()

    @Published var destinations: [Destination] = []
    @Published var packingLists: [PackingList] = []
    @Published var selectedCurrencies: [String] = []
    @Published var favoritePhrases: [String] = []
    @Published var viewedPhraseIds: Set<String> = []
    @Published var lastUsedTripId: String = ""
    @Published var lastVisitedSection: String = "currency"
    @Published var stats: UserStats = UserStats()
    @Published var unlockedAchievements: Set<String> = []
    @Published var hasSeenOnboarding: Bool = false
    @Published var bannerTitle: String?
    @Published var showSuccessFlash: Bool = false
    @Published var expenses: [TripExpense] = []
    @Published var timelineItems: [TimelineItem] = []
    @Published var journalPhotos: [JournalPhoto] = []
    @Published var quickNotes: [QuickNote] = []
    @Published var appearance: AppAppearance = .dark

    private let defaults = UserDefaults.standard
    private let destinationsKey = "tn_destinations"
    private let packingKey = "tn_packing"
    private let currenciesKey = "tn_currencies"
    private let favoritesKey = "tn_fav_phrases"
    private let viewedPhrasesKey = "tn_viewed_phrases"
    private let lastTripKey = "tn_last_trip"
    private let lastSectionKey = "tn_last_section"
    private let statsKey = "tn_stats"
    private let unlockedKey = "tn_unlocked"
    private let onboardingKey = "tn_onboarding"
    private let expensesKey = "tn_expenses"
    private let timelineKey = "tn_timeline"
    private let journalKey = "tn_journal"
    private let notesKey = "tn_quick_notes"
    private let appearanceKey = "tn_appearance"

    private var bannerQueue: [String] = []
    private var isShowingBanner = false

    private init() {
        load()
    }

    var upcomingDestination: Destination? {
        destinations
            .filter { !$0.isVisited && $0.plannedDate >= Calendar.current.startOfDay(for: Date()) }
            .sorted { $0.plannedDate < $1.plannedDate }
            .first
    }

    // MARK: - Destinations

    @discardableResult
    func addDestination(name: String, country: String, plannedDate: Date, notes: String) -> Destination? {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCountry = country.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, !trimmedCountry.isEmpty else { return nil }
        let destination = Destination(
            name: trimmedName,
            country: trimmedCountry,
            plannedDate: plannedDate,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        destinations.insert(destination, at: 0)
        stats.destinationsAdded += 1
        recordActivity()
        persist()
        flashSuccess()
        evaluateAchievements()
        HapticService.medium()
        HapticService.play(1057)
        return destination
    }

    func updateDestination(_ destination: Destination) {
        guard let idx = destinations.firstIndex(where: { $0.id == destination.id }) else { return }
        destinations[idx] = destination
        persist()
        HapticService.medium()
        HapticService.play(1057)
        flashSuccess()
    }

    func deleteDestination(_ destination: Destination) {
        destinations.removeAll { $0.id == destination.id }
        let photos = journalPhotos.filter { $0.destinationId == destination.id }
        PhotoStorageService.deleteAll(fileNames: photos.map(\.fileName))
        journalPhotos.removeAll { $0.destinationId == destination.id }
        expenses.removeAll { $0.destinationId == destination.id }
        timelineItems.removeAll { $0.destinationId == destination.id }
        persist()
        HapticService.warning()
    }

    func markVisited(_ destination: Destination) {
        guard let idx = destinations.firstIndex(where: { $0.id == destination.id }) else { return }
        guard !destinations[idx].isVisited else { return }
        destinations[idx].isVisited = true
        stats.tripsCompleted += 1
        stats.totalSessionsCompleted += 1
        recordActivity()
        persist()
        flashSuccess()
        evaluateAchievements()
        HapticService.success()
    }

    func setBudgetLimit(destinationId: UUID, limit: Double) {
        guard let idx = destinations.firstIndex(where: { $0.id == destinationId }) else { return }
        destinations[idx].budgetLimit = max(0, limit)
        persist()
        HapticService.light()
    }

    // MARK: - Packing

    @discardableResult
    func createPackingList(title: String, template: PackingTemplate? = nil) -> PackingList? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        var list = PackingList(title: trimmed)
        if let template {
            list.items = template.items.map { PackingItem(name: $0) }
        }
        packingLists.insert(list, at: 0)
        lastUsedTripId = list.id.uuidString
        recordActivity()
        persist()
        flashSuccess()
        HapticService.medium()
        HapticService.play(1057)
        return list
    }

    func updatePackingList(_ list: PackingList) {
        guard let idx = packingLists.firstIndex(where: { $0.id == list.id }) else { return }
        packingLists[idx] = list
        persist()
    }

    func deletePackingList(_ list: PackingList) {
        packingLists.removeAll { $0.id == list.id }
        if lastUsedTripId == list.id.uuidString {
            lastUsedTripId = packingLists.first?.id.uuidString ?? ""
        }
        persist()
        HapticService.warning()
    }

    func addPackingItem(listId: UUID, name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let idx = packingLists.firstIndex(where: { $0.id == listId }) else { return }
        packingLists[idx].items.append(PackingItem(name: trimmed))
        packingLists[idx].isCompleted = false
        lastUsedTripId = listId.uuidString
        persist()
        HapticService.medium()
        HapticService.play(1103)
        flashSuccess()
    }

    func togglePackingItem(listId: UUID, itemId: UUID) {
        guard let listIdx = packingLists.firstIndex(where: { $0.id == listId }),
              let itemIdx = packingLists[listIdx].items.firstIndex(where: { $0.id == itemId }) else { return }
        packingLists[listIdx].items[itemIdx].isChecked.toggle()
        HapticService.light()
        HapticService.play(1003)
        evaluateListCompletion(at: listIdx)
        persist()
    }

    func deletePackingItem(listId: UUID, itemId: UUID) {
        guard let listIdx = packingLists.firstIndex(where: { $0.id == listId }) else { return }
        packingLists[listIdx].items.removeAll { $0.id == itemId }
        evaluateListCompletion(at: listIdx)
        persist()
        HapticService.warning()
    }

    func movePackingItem(listId: UUID, from source: IndexSet, to destination: Int) {
        guard let listIdx = packingLists.firstIndex(where: { $0.id == listId }) else { return }
        packingLists[listIdx].items.move(fromOffsets: source, toOffset: destination)
        persist()
    }

    private func evaluateListCompletion(at listIdx: Int) {
        let list = packingLists[listIdx]
        let allChecked = !list.items.isEmpty && list.items.allSatisfy(\.isChecked)
        if allChecked && !list.isCompleted {
            packingLists[listIdx].isCompleted = true
            stats.checklistsCompleted += 1
            stats.totalSessionsCompleted += 1
            recordActivity()
            flashSuccess()
            evaluateAchievements()
            HapticService.success()
        } else if !allChecked {
            packingLists[listIdx].isCompleted = false
        }
    }

    // MARK: - Expenses

    func expenses(for destinationId: UUID) -> [TripExpense] {
        expenses.filter { $0.destinationId == destinationId }.sorted { $0.date > $1.date }
    }

    func totalSpent(for destinationId: UUID) -> Double {
        expenses(for: destinationId).reduce(0) { $0 + $1.amount }
    }

    func addExpense(destinationId: UUID, title: String, amount: Double, category: ExpenseCategory, date: Date) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, amount > 0 else { return }
        expenses.insert(
            TripExpense(destinationId: destinationId, title: trimmed, amount: amount, category: category, date: date),
            at: 0
        )
        persist()
        HapticService.medium()
        HapticService.play(1103)
        flashSuccess()
    }

    func deleteExpense(_ expense: TripExpense) {
        expenses.removeAll { $0.id == expense.id }
        persist()
        HapticService.warning()
    }

    // MARK: - Timeline

    func timeline(for destinationId: UUID) -> [TimelineItem] {
        timelineItems.filter { $0.destinationId == destinationId }.sorted { $0.date < $1.date }
    }

    func addTimelineItem(destinationId: UUID, title: String, detail: String, date: Date, kind: TimelineKind) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        timelineItems.append(
            TimelineItem(
                destinationId: destinationId,
                title: trimmed,
                detail: detail.trimmingCharacters(in: .whitespacesAndNewlines),
                date: date,
                kind: kind
            )
        )
        persist()
        HapticService.medium()
        HapticService.play(1103)
        flashSuccess()
    }

    func deleteTimelineItem(_ item: TimelineItem) {
        timelineItems.removeAll { $0.id == item.id }
        persist()
        HapticService.warning()
    }

    // MARK: - Journal

    func photos(for destinationId: UUID) -> [JournalPhoto] {
        journalPhotos.filter { $0.destinationId == destinationId }.sorted { $0.createdAt > $1.createdAt }
    }

    func addJournalPhoto(destinationId: UUID, imageData: Data, note: String) {
        guard let fileName = PhotoStorageService.saveJPEG(imageData) else { return }
        journalPhotos.insert(
            JournalPhoto(
                destinationId: destinationId,
                fileName: fileName,
                note: note.trimmingCharacters(in: .whitespacesAndNewlines)
            ),
            at: 0
        )
        persist()
        HapticService.success()
        flashSuccess()
    }

    func updateJournalNote(photoId: UUID, note: String) {
        guard let idx = journalPhotos.firstIndex(where: { $0.id == photoId }) else { return }
        journalPhotos[idx].note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        persist()
        HapticService.light()
    }

    func deleteJournalPhoto(_ photo: JournalPhoto) {
        PhotoStorageService.delete(fileName: photo.fileName)
        journalPhotos.removeAll { $0.id == photo.id }
        persist()
        HapticService.warning()
    }

    // MARK: - Quick Notes

    var sortedQuickNotes: [QuickNote] {
        quickNotes.sorted {
            if $0.isPinned != $1.isPinned { return $0.isPinned && !$1.isPinned }
            return $0.createdAt > $1.createdAt
        }
    }

    func addQuickNote(title: String, detail: String, pinned: Bool) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        quickNotes.insert(
            QuickNote(
                title: trimmed,
                detail: detail.trimmingCharacters(in: .whitespacesAndNewlines),
                isPinned: pinned
            ),
            at: 0
        )
        persist()
        HapticService.medium()
        HapticService.play(1007)
        flashSuccess()
    }

    func togglePinQuickNote(_ note: QuickNote) {
        guard let idx = quickNotes.firstIndex(where: { $0.id == note.id }) else { return }
        quickNotes[idx].isPinned.toggle()
        persist()
        HapticService.light()
    }

    func deleteQuickNote(_ note: QuickNote) {
        quickNotes.removeAll { $0.id == note.id }
        persist()
        HapticService.warning()
    }

    // MARK: - Appearance

    func setAppearance(_ value: AppAppearance) {
        appearance = value
        defaults.set(value.rawValue, forKey: appearanceKey)
        HapticService.light()
    }

    // MARK: - Reference

    func addCurrency(_ code: String) {
        guard !selectedCurrencies.contains(code) else { return }
        selectedCurrencies.append(code)
        recordActivity()
        persist()
        HapticService.medium()
        HapticService.play(1103)
        flashSuccess()
    }

    func removeCurrency(_ code: String) {
        selectedCurrencies.removeAll { $0 == code }
        persist()
        HapticService.light()
    }

    func toggleFavoritePhrase(_ id: String) {
        if favoritePhrases.contains(id) {
            favoritePhrases.removeAll { $0 == id }
            HapticService.light()
        } else {
            favoritePhrases.append(id)
            HapticService.medium()
            HapticService.play(1007)
            flashSuccess()
        }
        persist()
    }

    func recordPhraseView(_ id: String) {
        guard !viewedPhraseIds.contains(id) else { return }
        viewedPhraseIds.insert(id)
        stats.phrasesViewed += 1
        recordActivity()
        persist()
        evaluateAchievements()
    }

    func runConversion() {
        stats.conversionsRun += 1
        recordActivity()
        persist()
        evaluateAchievements()
        HapticService.medium()
        HapticService.play(1103)
        flashSuccess()
    }

    func setLastVisitedSection(_ section: String) {
        lastVisitedSection = section
        defaults.set(section, forKey: lastSectionKey)
    }

    // MARK: - Onboarding / Reset

    func completeOnboarding() {
        hasSeenOnboarding = true
        defaults.set(true, forKey: onboardingKey)
        HapticService.success()
    }

    func resetAll() {
        PhotoStorageService.deleteAll(fileNames: journalPhotos.map(\.fileName))
        destinations = []
        packingLists = []
        selectedCurrencies = []
        favoritePhrases = []
        viewedPhraseIds = []
        lastUsedTripId = ""
        lastVisitedSection = "currency"
        stats = UserStats()
        unlockedAchievements = []
        expenses = []
        timelineItems = []
        journalPhotos = []
        quickNotes = []
        bannerTitle = nil
        bannerQueue.removeAll()
        isShowingBanner = false
        persist()
        NotificationCenter.default.post(name: .dataReset, object: nil)
        HapticService.warning()
    }

    // MARK: - Achievements

    func evaluateAchievements() {
        for kind in AchievementKind.allCases {
            guard kind.isUnlocked(stats: stats) else { continue }
            let key = kind.rawValue
            guard !unlockedAchievements.contains(key) else { continue }
            unlockedAchievements.insert(key)
            enqueueBanner(kind.title)
        }
        persist()
    }

    private func enqueueBanner(_ title: String) {
        bannerQueue.append(title)
        presentNextBannerIfNeeded()
    }

    private func presentNextBannerIfNeeded() {
        guard !isShowingBanner, let next = bannerQueue.first else { return }
        bannerQueue.removeFirst()
        isShowingBanner = true
        HapticService.success()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            bannerTitle = next
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            withAnimation(.easeOut(duration: 0.35)) {
                self?.bannerTitle = nil
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self?.isShowingBanner = false
                self?.presentNextBannerIfNeeded()
            }
        }
    }

    func flashSuccess() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            showSuccessFlash = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            withAnimation(.easeOut(duration: 0.3)) {
                self?.showSuccessFlash = false
            }
        }
    }

    // MARK: - Persistence

    private func recordActivity() {
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        let today = formatter.string(from: Date())
        if stats.lastActiveDay.isEmpty {
            stats.streakDays = 1
            stats.lastActiveDay = today
            return
        }
        if stats.lastActiveDay == today { return }
        if let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()),
           formatter.string(from: yesterday) == stats.lastActiveDay {
            stats.streakDays += 1
        } else {
            stats.streakDays = 1
        }
        stats.lastActiveDay = today
    }

    private func load() {
        hasSeenOnboarding = defaults.bool(forKey: onboardingKey)
        lastUsedTripId = defaults.string(forKey: lastTripKey) ?? ""
        lastVisitedSection = defaults.string(forKey: lastSectionKey) ?? "currency"
        if let raw = defaults.string(forKey: appearanceKey),
           let value = AppAppearance(rawValue: raw) {
            appearance = value
        }
        if let data = defaults.data(forKey: destinationsKey),
           let decoded = try? JSONDecoder().decode([Destination].self, from: data) {
            destinations = decoded
        }
        if let data = defaults.data(forKey: packingKey),
           let decoded = try? JSONDecoder().decode([PackingList].self, from: data) {
            packingLists = decoded
        }
        if let data = defaults.data(forKey: expensesKey),
           let decoded = try? JSONDecoder().decode([TripExpense].self, from: data) {
            expenses = decoded
        }
        if let data = defaults.data(forKey: timelineKey),
           let decoded = try? JSONDecoder().decode([TimelineItem].self, from: data) {
            timelineItems = decoded
        }
        if let data = defaults.data(forKey: journalKey),
           let decoded = try? JSONDecoder().decode([JournalPhoto].self, from: data) {
            journalPhotos = decoded
        }
        if let data = defaults.data(forKey: notesKey),
           let decoded = try? JSONDecoder().decode([QuickNote].self, from: data) {
            quickNotes = decoded
        }
        if let arr = defaults.array(forKey: currenciesKey) as? [String] {
            selectedCurrencies = arr
        }
        if let arr = defaults.array(forKey: favoritesKey) as? [String] {
            favoritePhrases = arr
        }
        if let arr = defaults.array(forKey: viewedPhrasesKey) as? [String] {
            viewedPhraseIds = Set(arr)
        }
        if let data = defaults.data(forKey: statsKey),
           let decoded = try? JSONDecoder().decode(UserStats.self, from: data) {
            stats = decoded
        }
        if let arr = defaults.array(forKey: unlockedKey) as? [String] {
            unlockedAchievements = Set(arr)
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(destinations) {
            defaults.set(data, forKey: destinationsKey)
        }
        if let data = try? JSONEncoder().encode(packingLists) {
            defaults.set(data, forKey: packingKey)
        }
        if let data = try? JSONEncoder().encode(stats) {
            defaults.set(data, forKey: statsKey)
        }
        if let data = try? JSONEncoder().encode(expenses) {
            defaults.set(data, forKey: expensesKey)
        }
        if let data = try? JSONEncoder().encode(timelineItems) {
            defaults.set(data, forKey: timelineKey)
        }
        if let data = try? JSONEncoder().encode(journalPhotos) {
            defaults.set(data, forKey: journalKey)
        }
        if let data = try? JSONEncoder().encode(quickNotes) {
            defaults.set(data, forKey: notesKey)
        }
        defaults.set(selectedCurrencies, forKey: currenciesKey)
        defaults.set(favoritePhrases, forKey: favoritesKey)
        defaults.set(Array(viewedPhraseIds), forKey: viewedPhrasesKey)
        defaults.set(lastUsedTripId, forKey: lastTripKey)
        defaults.set(lastVisitedSection, forKey: lastSectionKey)
        defaults.set(Array(unlockedAchievements), forKey: unlockedKey)
        defaults.set(hasSeenOnboarding, forKey: onboardingKey)
        defaults.set(appearance.rawValue, forKey: appearanceKey)
    }
}
