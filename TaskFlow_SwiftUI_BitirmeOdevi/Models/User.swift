import Foundation
import FirebaseFirestore

struct UserAuthModel: Hashable {
    let email: String
    let password: String
}

struct UserAuthResponseModel {
    let uid: String
    let email: String
    let displayName: String
    let photoURL: String
    let isEmailVerified: Bool
}

// Firestore'dan gelecek kullanıcı listesi için
struct UserItem: Identifiable, Hashable, Codable {
    var id: String
    var uid: String?  // Firebase Auth UID
    var name: String
    var email: String?
    var role: String?

    enum CodingKeys: String, CodingKey {
        case id
        case uid
        case name
        case email
        case role
    }
}
