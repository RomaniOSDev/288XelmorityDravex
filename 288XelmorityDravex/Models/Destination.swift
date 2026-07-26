import Foundation

struct Destination: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var country: String
    var plannedDate: Date
    var notes: String
    var isVisited: Bool = false
    var budgetLimit: Double = 0

    enum CodingKeys: String, CodingKey {
        case id, name, country, plannedDate, notes, isVisited, budgetLimit
    }

    init(
        id: UUID = UUID(),
        name: String,
        country: String,
        plannedDate: Date,
        notes: String,
        isVisited: Bool = false,
        budgetLimit: Double = 0
    ) {
        self.id = id
        self.name = name
        self.country = country
        self.plannedDate = plannedDate
        self.notes = notes
        self.isVisited = isVisited
        self.budgetLimit = budgetLimit
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decode(String.self, forKey: .name)
        country = try c.decode(String.self, forKey: .country)
        plannedDate = try c.decode(Date.self, forKey: .plannedDate)
        notes = try c.decodeIfPresent(String.self, forKey: .notes) ?? ""
        isVisited = try c.decodeIfPresent(Bool.self, forKey: .isVisited) ?? false
        budgetLimit = try c.decodeIfPresent(Double.self, forKey: .budgetLimit) ?? 0
    }
}
