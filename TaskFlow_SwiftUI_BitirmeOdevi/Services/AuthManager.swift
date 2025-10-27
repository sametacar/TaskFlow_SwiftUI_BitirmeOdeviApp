import Foundation

import FirebaseAuth

class AuthManager: ObservableObject {
    static let shared = AuthManager()

    @Published var currentUser: FirebaseAuth.User?
    @Published var userToken: String?
    @Published var currentUserRole: String?
    @Published var currentUserName: String?

    private let userDefaults = UserDefaults.standard
    private let tokenKey = "userToken"
    private let userIdKey = "userId"
    private let userRoleKey = "userRole"
    private let userNameKey = "userName"

    private let userService = UserService.shared

    private init() {
        loadUserFromDefaults()
    }

    func saveUser(_ user: FirebaseAuth.User) async {
        await MainActor.run {
            self.currentUser = user
        }

        // Token al
        do {
            let token = try await user.getIDToken()

            await MainActor.run {
                self.userToken = token
            }

            // UserDefaults'a token ve userId kaydet
            userDefaults.set(token, forKey: tokenKey)
            userDefaults.set(user.uid, forKey: userIdKey)
            userDefaults.synchronize()

            print("AuthManager: Token kaydedildi, şimdi user bilgileri çekiliyor...")

            await fetchAndSaveUserInfo(uid: user.uid)
        } catch {
            print("AuthManager: Token alınamadı: \(error.localizedDescription)")
        }
    }

    // Firestore'dan user bilgilerini çek ve kaydet
    private func fetchAndSaveUserInfo(uid: String) async {
        // Biraz bekle (Firestore'un hazır olması için)
        try? await _Concurrency.Task.sleep(nanoseconds: 500_000_000) // 0.5 saniye

        do {
            let users = try await userService.fetchUsers()

            if users.isEmpty {
                print("AuthManager hiç kullanıcı gelmedi")
            }

            // Tüm kullanıcıları logla
            for user in users {
                print("AuthManager: User - ID: \(user.id), Name: \(user.name), Email: \(user.email ?? "nil"), Role: \(user.role ?? "nil")")
            }

            var userItem: UserItem?

            //  UID ile ara
            userItem = users.first(where: { $0.id == uid })

            if userItem == nil {
                //  Email ile ara
                if let currentUserEmail = self.currentUser?.email {
                    userItem = users.first(where: { $0.email?.lowercased() == currentUserEmail.lowercased() })
                }
            }

            if let userItem = userItem {
                let role = userItem.role ?? "user" // Default: user
                let name = userItem.name

                await MainActor.run {
                    self.currentUserRole = role
                    self.currentUserName = name
                }

                userDefaults.set(role, forKey: userRoleKey)
                userDefaults.set(name, forKey: userNameKey)
                userDefaults.synchronize()
            } else {
                // Default değerler
                await MainActor.run {
                    self.currentUserRole = "user"
                    self.currentUserName = "Kullanıcı"
                }
                userDefaults.set("user", forKey: userRoleKey)
                userDefaults.set("Kullanıcı", forKey: userNameKey)
                userDefaults.synchronize()
            }
        } catch {
            print("AuthManager: User bilgileri alınırken hata: \(error.localizedDescription)")
 
           // Default değerler
            await MainActor.run {
                self.currentUserRole = "user"
                self.currentUserName = "Kullanıcı"
            }
            userDefaults.set("user", forKey: userRoleKey)
            userDefaults.set("Kullanıcı", forKey: userNameKey)
            userDefaults.synchronize()
        }
    }

    func loadUserFromDefaults() {
        if let token = userDefaults.string(forKey: tokenKey),
           let _ = userDefaults.string(forKey: userIdKey) {
            self.userToken = token

            // Role
            if let role = userDefaults.string(forKey: userRoleKey) {
                self.currentUserRole = role
            }

            // İsmi yükle
            if let name = userDefaults.string(forKey: userNameKey) {
                self.currentUserName = name
            }

            // Firebase'den güncel user bilgisini al
            if let firebaseUser = Auth.auth().currentUser {
                self.currentUser = firebaseUser
            }
        }
    }

    func logout() {
        currentUser = nil
        userToken = nil
        currentUserRole = nil
        currentUserName = nil
        userDefaults.removeObject(forKey: tokenKey)
        userDefaults.removeObject(forKey: userIdKey)
        userDefaults.removeObject(forKey: userRoleKey)
        userDefaults.removeObject(forKey: userNameKey)
        userDefaults.synchronize()

        try? Auth.auth().signOut()
    }

    // Admin kontrolü
    var isAdmin: Bool {
        return currentUserRole?.lowercased() == "admin"
    }

    var isAuthenticated: Bool {
        return currentUser != nil && userToken != nil
    }
}
