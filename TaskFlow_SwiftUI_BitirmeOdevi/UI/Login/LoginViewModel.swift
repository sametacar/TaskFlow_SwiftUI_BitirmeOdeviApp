import Foundation

@MainActor
class LoginViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let loginService = LoginService.shared
    private let authManager = AuthManager.shared

    func login() {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Email ve şifre gerekli"
            return
        }

        errorMessage = nil
        isLoading = true

        _Concurrency.Task {
            do {
                let user = try await loginService.signIn(email: email, password: password)
                // Kullanıcıyı kaydet
                await authManager.saveUser(user)
                print("Giriş başarılı: \(user.uid)")
                isLoading = false
            } catch {
                errorMessage = AuthError(error)
                isLoading = false
            }
        }
    }

    private func AuthError(_ error: Error) -> String {
        let errorMessage = error.localizedDescription.lowercased()

        if errorMessage.contains("expired") ||
           errorMessage.contains("invalid") ||
           errorMessage.contains("wrong-password") ||
           errorMessage.contains("user-not-found") {
            return "Kullanıcı adı veya şifre yanlış"
        }

        if errorMessage.contains("network") {
            return "İnternet bağlantınızı kontrol edin"
        }

        return "Giriş yapılamadı. Lütfen tekrar deneyin"
    }
}
