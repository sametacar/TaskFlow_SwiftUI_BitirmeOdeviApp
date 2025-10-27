import Foundation
import FirebaseFirestore
import SwiftData

@Model
class Task: Identifiable, Codable, @unchecked Sendable {
    @Attribute(.unique) var id: String
    var title: String
    var taskDescription: String
    var slaTime: Date
    var assignedUser: String
    var statusRawValue: String // Enum
    var locationLat: Double
    var locationLong: Double
    var priority: Int
    var categoryRawValue: String
    var owner: String
    var createdAt: Date
    var updatedAt: Date

    
    var status: TaskStatus {
        get { TaskStatus(rawValue: statusRawValue) ?? .planned }
        set { statusRawValue = newValue.rawValue }
    }

    var category: Category {
        get { Category(rawValue: categoryRawValue) ?? .category_1 }
        set { categoryRawValue = newValue.rawValue }
    }

    var locationString: String {
        return "Lat: \(String(format: "%.6f", locationLat)), Long: \(String(format: "%.6f", locationLong))"
    }

    
    var description: String {
        get { taskDescription }
        set { taskDescription = newValue }
    }

    init(
        id: String = UUID().uuidString,
        title: String,
        description: String,
        slaTime: Date,
        assignedUser: String,
        status: TaskStatus,
        locationLat: Double,
        locationLong: Double,
        priority: Int,
        category: Category,
        owner: String,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.taskDescription = description
        self.slaTime = slaTime
        self.assignedUser = assignedUser
        self.statusRawValue = status.rawValue
        self.locationLat = locationLat
        self.locationLong = locationLong
        self.priority = priority
        self.categoryRawValue = category.rawValue
        self.owner = owner
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    // Codable implementation
    enum CodingKeys: String, CodingKey {
        case id, title, taskDescription = "description", slaTime, assignedUser
        case statusRawValue = "status", locationLat, locationLong, priority
        case categoryRawValue = "category", owner, createdAt, updatedAt
    }

    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        taskDescription = try container.decode(String.self, forKey: .taskDescription)
        slaTime = try container.decode(Date.self, forKey: .slaTime)
        assignedUser = try container.decode(String.self, forKey: .assignedUser)
        statusRawValue = try container.decode(String.self, forKey: .statusRawValue)
        locationLat = try container.decode(Double.self, forKey: .locationLat)
        locationLong = try container.decode(Double.self, forKey: .locationLong)
        priority = try container.decode(Int.self, forKey: .priority)
        categoryRawValue = try container.decode(String.self, forKey: .categoryRawValue)
        owner = try container.decode(String.self, forKey: .owner)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(taskDescription, forKey: .taskDescription)
        try container.encode(slaTime, forKey: .slaTime)
        try container.encode(assignedUser, forKey: .assignedUser)
        try container.encode(statusRawValue, forKey: .statusRawValue)
        try container.encode(locationLat, forKey: .locationLat)
        try container.encode(locationLong, forKey: .locationLong)
        try container.encode(priority, forKey: .priority)
        try container.encode(categoryRawValue, forKey: .categoryRawValue)
        try container.encode(owner, forKey: .owner)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
    }
}

enum TaskStatus: String, CaseIterable, Identifiable, Codable {
    case planned = "Planlandı"
    case willDo = "Yapılacak"
    case onWorking = "Çalışmada"
    case onCheck = "Kontrol"
    case done = "Tamamlandı"

    var id: String { self.rawValue }
    var displayName: String { self.rawValue }
}

enum Category: String, CaseIterable, Identifiable, Codable {
    case category_1 = "Kategori 1"
    case category_2 = "Kategori 2"
    case category_3 = "Kategori 3"
    case category_4 = "Kategori 4"

    var id: String { self.rawValue }
    var displayName: String { self.rawValue }
}
