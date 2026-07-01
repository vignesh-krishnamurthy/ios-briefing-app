import SwiftUI

struct LoginView: View {
    @Environment(AuthManager.self) private var authManager

    @State private var email    = ""
    @State private var password = ""
    @State private var isLoading    = false
    @State private var errorMessage: String? = nil

    @FocusState private var focus: Field?
    private enum Field { case email, password }

    var body: some View {
        // NavigationStack lives here so we can push SignupView without
        // the parent app needing to manage that navigation.
        NavigationStack {
            VStack(spacing: 0) {
                Spacer()
                logoSection
                    .padding(.bottom, 40)
                formSection
                    .padding(.horizontal, 24)
                Spacer()
                signupFooter
                    .padding(.bottom, 32)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: - Logo

    private var logoSection: some View {
        VStack(spacing: 10) {
            Image(systemName: "newspaper.fill")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
            Text("Briefing")
                .font(.largeTitle.bold())
        }
    }

    // MARK: - Form

    private var formSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Welcome back")
                .font(.title2.bold())

            // Email
            TextField("Email", text: $email)
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .focused($focus, equals: .email)
                .onSubmit { focus = .password }
                .fieldStyle()

            // Password
            SecureField("Password", text: $password)
                .textContentType(.password)
                .focused($focus, equals: .password)
                .onSubmit { Task { await submit() } }
                .fieldStyle()

            // Error message
            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            // Login button
            Button {
                Task { await submit() }
            } label: {
                Group {
                    if isLoading {
                        ProgressView().tint(.white)
                    } else {
                        Text("Log In").fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(isLoading || email.isEmpty || password.isEmpty)
        }
    }

    // MARK: - Footer

    private var signupFooter: some View {
        HStack(spacing: 4) {
            Text("Don't have an account?")
                .foregroundStyle(.secondary)
            NavigationLink("Sign Up") {
                SignupView()
            }
        }
        .font(.subheadline)
    }

    // MARK: - Action

    private func submit() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        do {
            try await authManager.login(email: email, password: password)
            // isAuthenticated flips to true → BriefingApp switches to the main TabView
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

// MARK: - Shared field style

/// Applies the rounded-background look used by all auth form fields.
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
