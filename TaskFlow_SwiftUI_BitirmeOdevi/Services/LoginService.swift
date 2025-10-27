import Foundation
import FirebaseAuth

class LoginService {
    static let shared = LoginService()

    private init() {}

    func signIn(email: String, password: String) async throws -> FirebaseAuth.User {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        return result.user
    }

    func signOut() throws {
        try Auth.auth().signOut()
    }
}
