import SwiftUI

struct SignupView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(\.dismiss) private var dismiss

    @State private var firstName = ""
    @State private var lastName  = ""
    @State private var email     = ""
    @State private var password  = ""
    @State private var isLoading     = false
    @State private var errorMessage: String? = nil

    @FocusState private var focus: Field?
    private enum Field { case firstName, lastName, email, password }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Create account")
                    .font(.title.bold())
                    .padding(.bottom, 6)

                // First / Last name side by side
                HStack(spacing: 12) {
                    TextField("First name", text: $firstName)
                        .textContentType(.givenName)
                        .focused($focus, equals: .firstName)
                        .onSubmit { focus = .lastName }
                        .fieldStyle()

                    TextField("Last name", text: $lastName)
                        .textContentType(.familyName)
                        .focused($focus, equals: .lastName)
                        .onSubmit { focus = .email }
                        .fieldStyle()
                }

                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .focused($focus, equals: .email)
                    .onSubmit { focus = .password }
                    .fieldStyle()

                SecureField("Password", text: $password)
                    .textContentType(.newPassword)
                    .focused($focus, equals: .password)
                    .onSubmit { Task { await submit() } }
                    .fieldStyle()

                if let error = errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                Button {
                    Task { await submit() }
                } label: {
                    Group {
                        if isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text("Sign Up").fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(isLoading || firstName.isEmpty || lastName.isEmpty
                          || email.isEmpty || password.isEmpty)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .navigationTitle("Sign Up")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Action

    private func submit() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        do {
            // signup() calls login() internally, so isAuthenticated flips to true
            // and BriefingApp switches to the feed automatically.
            try await authManager.signup(
                firstName: firstName,
                lastName: lastName,
                email: email,
                password: password
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

// MARK: - Field style (mirrors LoginView)

private struct FieldStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10))
    }
}

extension View {
    fileprivate func fieldStyle() -> some View {
        modifier(FieldStyle())
    }
}
