import Foundation

struct PackingItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var isChecked: Bool = false
}

struct PackingList: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var items: [PackingItem] = []
    var isCompleted: Bool = false

    var checkedCount: Int { items.filter(\.isChecked).count }
    var totalCount: Int { items.count }
}
