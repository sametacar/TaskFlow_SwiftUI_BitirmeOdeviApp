//
//  UserService.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by vili on 21.10.2025.
//

import Foundation
import FirebaseFirestore

class UserService {
    static let shared = UserService()
    private let db = Firestore.firestore()

    private init() {}

    func fetchUsers() async throws -> [UserItem] {
        let snapshot = try await db.collection("users").document("1").getDocument()

        guard let data = snapshot.data() else {
            print("UserService: Firestore'dan veri gelmedi")
            return []
        }

        print("UserService: Firestore raw data:")
        for (key, value) in data {
            print("  Key: \(key), Value: \(value)")
        }

        let users = data.compactMap { (key, value) -> UserItem? in
            guard let userDict = value as? [String: Any] else {
                print("UserService: \(key) için userDict oluşturulamadı")
                return nil
            }

            guard let name = userDict["name"] as? String else {
                print("UserService: \(key) için name bulunamadı. userDict: \(userDict)")
                return nil
            }

            // Key'i id olarak kullan (eğer userDict'te id yoksa)
            let id = userDict["id"] as? String ?? key

            // UID'yi hem büyük hem küçük harfle dene
            let uid = userDict["UID"] as? String ?? userDict["uid"] as? String

            let email = userDict["email"] as? String
            let role = userDict["role"] as? String

            return UserItem(
                id: id,
                uid: uid,
                name: name,
                email: email,
                role: role
            )
        }

        return users
    }
}
