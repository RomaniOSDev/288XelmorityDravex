import Foundation

enum AchievementKind: String, Codable, CaseIterable {
    case firstDestination
    case globetrotter
    case packingPro
    case checklistChampion
    case phraseFinder
    case conversionGuru
    case journeyStarter
    case worldExplorer

    var title: String {
        switch self {
        case .firstDestination: return "First Destination"
        case .globetrotter: return "Globetrotter"
        case .packingPro: return "Packing Pro"
        case .checklistChampion: return "Checklist Champion"
        case .phraseFinder: return "Phrase Finder"
        case .conversionGuru: return "Conversion Guru"
        case .journeyStarter: return "Journey Starter"
        case .worldExplorer: return "World Explorer"
        }
    }

    var detail: String {
        switch self {
        case .firstDestination: return "Added your first destination to the tracker"
        case .globetrotter: return "Added ten destinations"
        case .packingPro: return "Completed five packing checklists"
        case .checklistChampion: return "Completed fifteen packing checklists"
        case .phraseFinder: return "Viewed ten different phrases"
        case .conversionGuru: return "Ran twenty currency conversions"
        case .journeyStarter: return "Completed your first trip"
        case .worldExplorer: return "Completed twenty-five trips"
        }
    }

    var icon: String {
        switch self {
        case .firstDestination: return "airplane"
        case .globetrotter: return "globe.americas.fill"
        case .packingPro: return "suitcase.fill"
        case .checklistChampion: return "checklist"
        case .phraseFinder: return "text.bubble.fill"
        case .conversionGuru: return "dollarsign.circle.fill"
        case .journeyStarter: return "flag.fill"
        case .worldExplorer: return "map.fill"
        }
    }

    var goal: Int {
        switch self {
        case .firstDestination: return 1
        case .globetrotter: return 10
        case .packingPro: return 5
        case .checklistChampion: return 15
        case .phraseFinder: return 10
        case .conversionGuru: return 20
        case .journeyStarter: return 1
        case .worldExplorer: return 25
        }
    }

    func progress(stats: UserStats) -> Int {
        switch self {
        case .firstDestination, .globetrotter: return stats.destinationsAdded
        case .packingPro, .checklistChampion: return stats.checklistsCompleted
        case .phraseFinder: return stats.phrasesViewed
        case .conversionGuru: return stats.conversionsRun
        case .journeyStarter, .worldExplorer: return stats.tripsCompleted
        }
    }

    func isUnlocked(stats: UserStats) -> Bool {
        progress(stats: stats) >= goal
    }
}

struct UserStats: Codable, Equatable {
    var destinationsAdded: Int = 0
    var checklistsCompleted: Int = 0
    var phrasesViewed: Int = 0
    var conversionsRun: Int = 0
    var tripsCompleted: Int = 0
    var streakDays: Int = 0
    var lastActiveDay: String = ""
    var totalMinutesUsed: Int = 0
    var totalSessionsCompleted: Int = 0
}

extension Notification.Name {
    static let dataReset = Notification.Name("dataReset")
}
