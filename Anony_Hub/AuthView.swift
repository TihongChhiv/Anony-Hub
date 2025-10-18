import SwiftUI

struct AuthView: View {
    var body: some View {
        NavigationStack {
            SignInView()
        }
    }
}

// MARK: - Sign In (CENTERED)
struct SignInView: View {
    @EnvironmentObject var state: AppState

    @State private var user = ""
    @State private var pass = ""
    @State private var error: String? = nil
    @FocusState private var focusedField: Field?

    enum Field { case user, pass }

    var body: some View {
        VStack(spacing: 24) {
            // Title
            VStack(spacing: 6) {
                Text("Welcome to AnonHub")
                    .font(.largeTitle).bold()
                    .multilineTextAlignment(.center)
                Text("Sign in")
                    .font(.title3).bold()
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, alignment: .center)

            // Inputs
            VStack(spacing: 14) {
                TextField("User Name", text: $user)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                    .focused($focusedField, equals: .user)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .pass }

                SecureField("Password", text: $pass)
                    .padding()
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                    .focused($focusedField, equals: .pass)
                    .submitLabel(.go)
                    .onSubmit { signIn() }
            }
            .frame(maxWidth: 400) // keeps fields from stretching too wide on iPad
            .frame(maxWidth: .infinity, alignment: .center)

            // Button
            Button(action: signIn) {
                Text("Sign in")
                    .frame(maxWidth: .infinity).padding()
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: 400)
            .frame(maxWidth: .infinity, alignment: .center)

            // Error
            if let error {
                Text(error)
                    .foregroundStyle(.red)
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
            }

            // Footer link (centered)
            HStack(spacing: 6) {
                Text("New user?")
                NavigationLink("Sign up") { SignUpView() }
                    .fontWeight(.semibold)
            }
            .font(.body)
            .frame(maxWidth: .infinity, alignment: .center)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func signIn() {
        let msg = state.signIn(username: user, password: pass)
        if let msg { error = msg } else { error = nil }
    }
}

// MARK: - Sign Up (CENTERED)
struct SignUpView: View {
    @EnvironmentObject var state: AppState

    @State private var user = ""
    @State private var confirmUser = ""
    @State private var pass = ""
    @State private var confirmPass = ""
    @State private var error: String? = nil
    @FocusState private var focusedField: Field?

    enum Field { case user, confirmUser, pass, confirmPass }

    var body: some View {
        VStack(spacing: 24) {
            // Title
            VStack(spacing: 6) {
                Text("Create your account")
                    .font(.largeTitle).bold()
                    .multilineTextAlignment(.center)
                Text("Sign up")
                    .font(.title3).bold()
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, alignment: .center)

            // Inputs
            VStack(spacing: 14) {
                TextField("User Name", text: $user)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                    .focused($focusedField, equals: .user)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .confirmUser }

                TextField("Confirm User Name", text: $confirmUser)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                    .focused($focusedField, equals: .confirmUser)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .pass }

                SecureField("Password", text: $pass)
                    .padding()
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                    .focused($focusedField, equals: .pass)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .confirmPass }

                SecureField("Confirm Password", text: $confirmPass)
                    .padding()
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                    .focused($focusedField, equals: .confirmPass)
                    .submitLabel(.go)
                    .onSubmit { signUp() }
            }
            .frame(maxWidth: 400)
            .frame(maxWidth: .infinity, alignment: .center)

            // Button
            Button(action: signUp) {
                Text("Create account")
                    .frame(maxWidth: .infinity).padding()
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: 400)
            .frame(maxWidth: .infinity, alignment: .center)

            // Error
            if let error {
                Text(error)
                    .foregroundStyle(.red)
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
            }

            // Footer link (centered)
            HStack(spacing: 6) {
                Text("Already have an account?")
                NavigationLink("Sign in") { SignInView() }
                    .fontWeight(.semibold)
            }
            .font(.body)
            .frame(maxWidth: .infinity, alignment: .center)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func signUp() {
        // Local validation before asking AppState
        let u = user.trimmingCharacters(in: .whitespacesAndNewlines)
        let cu = confirmUser.trimmingCharacters(in: .whitespacesAndNewlines)
        let p = pass.trimmingCharacters(in: .whitespacesAndNewlines)
        let cp = confirmPass.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !u.isEmpty, !cu.isEmpty, !p.isEmpty, !cp.isEmpty else {
            error = "All fields are required."
            return
        }
        guard u.count >= 4 else {
            error = "Username must be at least 4 characters."
            return
        }
        guard u.caseInsensitiveCompare(cu) == .orderedSame else {
            error = "User names do not match."
            return
        }
        guard p.count >= 6 else {
            error = "Password must be at least 6 characters."
            return
        }
        guard p == cp else {
            error = "Passwords do not match."
            return
        }

        if let msg = state.signUp(username: u, password: p) {
            error = msg
        } else {
            error = nil
        }
    }
}
