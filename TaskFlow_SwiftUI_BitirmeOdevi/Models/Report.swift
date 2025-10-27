
import Foundation
import SwiftData

@Model
class Report: Identifiable, Codable, @unchecked Sendable {
    @Attribute(.unique) var id: String
    var taskId: String
    var taskTitle: String
    var taskDescription: String
    var taskStatus: String
    var assignedUser: String
    var owner: String
    var priority: Int
    var category: String
    var slaTime: Date
    var createdAt: Date
    var completedAt: Date
    var pdfFileName: String

    enum CodingKeys: String, CodingKey {
        case id, taskId, taskTitle, taskDescription, taskStatus
        case assignedUser, owner, priority, category, slaTime
        case createdAt, completedAt, pdfFileName
    }

    init(
        id: String = UUID().uuidString,
        taskId: String,
        taskTitle: String,
        taskDescription: String,
        taskStatus: String,
        assignedUser: String,
        owner: String,
        priority: Int,
        category: String,
        slaTime: Date,
        createdAt: Date,
        completedAt: Date,
        pdfFileName: String
    ) {
        self.id = id
        self.taskId = taskId
        self.taskTitle = taskTitle
        self.taskDescription = taskDescription
        self.taskStatus = taskStatus
        self.assignedUser = assignedUser
        self.owner = owner
        self.priority = priority
        self.category = category
        self.slaTime = slaTime
        self.createdAt = createdAt
        self.completedAt = completedAt
        self.pdfFileName = pdfFileName
    }

    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        taskId = try container.decode(String.self, forKey: .taskId)
        taskTitle = try container.decode(String.self, forKey: .taskTitle)
        taskDescription = try container.decode(String.self, forKey: .taskDescription)
        taskStatus = try container.decode(String.self, forKey: .taskStatus)
        assignedUser = try container.decode(String.self, forKey: .assignedUser)
        owner = try container.decode(String.self, forKey: .owner)
        priority = try container.decode(Int.self, forKey: .priority)
        category = try container.decode(String.self, forKey: .category)
        slaTime = try container.decode(Date.self, forKey: .slaTime)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        completedAt = try container.decode(Date.self, forKey: .completedAt)
        pdfFileName = try container.decode(String.self, forKey: .pdfFileName)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(taskId, forKey: .taskId)
        try container.encode(taskTitle, forKey: .taskTitle)
        try container.encode(taskDescription, forKey: .taskDescription)
        try container.encode(taskStatus, forKey: .taskStatus)
        try container.encode(assignedUser, forKey: .assignedUser)
        try container.encode(owner, forKey: .owner)
        try container.encode(priority, forKey: .priority)
        try container.encode(category, forKey: .category)
        try container.encode(slaTime, forKey: .slaTime)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(completedAt, forKey: .completedAt)
        try container.encode(pdfFileName, forKey: .pdfFileName)
    }
}
