import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()

    var body: some View {
        ZStack {
            Color(red: 0.1, green: 0.1, blue: 0.1)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // Login Form
                VStack(spacing: 15) {
                    Text("Giriş")
                        .font(.title)
                        .foregroundColor(.white)
                       
                    TextField("E-mail", text: $viewModel.email)
                        .textFieldStyle(SimpleTextFieldStyle())
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)

                    SecureField("Şifre", text: $viewModel.password)
                        .textFieldStyle(SimpleTextFieldStyle())

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                    }

                    Button("Giriş Yap") {
                        viewModel.login()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(viewModel.isLoading)
                } //: VStack
                .padding(.horizontal, 30)
                .padding(.top, 80)

                Spacer()
            } //: VStack
        } //: ZStack
    } //: body
}

struct SimpleTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(.gray.opacity(0.25))
            .cornerRadius(8)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .fontWeight(.bold)
            .cornerRadius(8)
    }
}

#Preview {
    LoginView()
        .preferredColorScheme(.dark)
}
