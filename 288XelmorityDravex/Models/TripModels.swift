import Foundation
import SwiftUI

enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }

    var preferredColorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum ExpenseCategory: String, CaseIterable, Identifiable, Codable {
    case transport
    case lodging
    case food
    case activities
    case shopping
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .transport: return "Transport"
        case .lodging: return "Lodging"
        case .food: return "Food"
        case .activities: return "Activities"
        case .shopping: return "Shopping"
        case .other: return "Other"
        }
    }

    var icon: String {
        switch self {
        case .transport: return "airplane"
        case .lodging: return "bed.double.fill"
        case .food: return "fork.knife"
        case .activities: return "ticket.fill"
        case .shopping: return "bag.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}

struct TripExpense: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var destinationId: UUID
    var title: String
    var amount: Double
    var category: ExpenseCategory
    var date: Date = Date()
}

enum TimelineKind: String, CaseIterable, Identifiable, Codable {
    case flight
    case hotel
    case activity
    case transport
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .flight: return "Flight"
        case .hotel: return "Hotel"
        case .activity: return "Activity"
        case .transport: return "Transport"
        case .other: return "Other"
        }
    }

    var icon: String {
        switch self {
        case .flight: return "airplane.departure"
        case .hotel: return "building.2.fill"
        case .activity: return "star.fill"
        case .transport: return "tram.fill"
        case .other: return "mappin.circle.fill"
        }
    }
}

struct TimelineItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var destinationId: UUID
    var title: String
    var detail: String = ""
    var date: Date
    var kind: TimelineKind
}

struct JournalPhoto: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var destinationId: UUID
    var fileName: String
    var note: String = ""
    var createdAt: Date = Date()
}

struct QuickNote: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var detail: String = ""
    var isPinned: Bool = false
    var createdAt: Date = Date()
}

enum PackingTemplate: String, CaseIterable, Identifiable {
    case beach
    case city
    case business
    case hiking

    var id: String { rawValue }

    var title: String {
        switch self {
        case .beach: return "Beach"
        case .city: return "City"
        case .business: return "Business"
        case .hiking: return "Hiking"
        }
    }

    var icon: String {
        switch self {
        case .beach: return "sun.max.fill"
        case .city: return "building.2.fill"
        case .business: return "briefcase.fill"
        case .hiking: return "figure.hiking"
        }
    }

    var items: [String] {
        switch self {
        case .beach:
            return ["Swimsuit", "Sunscreen", "Sunglasses", "Flip-flops", "Beach towel", "Hat", "Light shirt", "Shorts", "Power bank", "Passport"]
        case .city:
            return ["Comfortable shoes", "Day backpack", "City map / offline maps", "Light jacket", "Umbrella", "Reusable bottle", "Camera", "Adapters", "Metro card", "Passport"]
        case .business:
            return ["Suit / blazer", "Dress shoes", "Laptop", "Chargers", "Business cards", "Documents folder", "Tie / scarf", "Toiletry kit", "Portable steamer", "Passport"]
        case .hiking:
            return ["Hiking boots", "Rain jacket", "Water bottle", "Trail snacks", "First-aid kit", "Headlamp", "Layers", "Socks (extra)", "Navigation app offline", "Passport"]
        }
    }
}
