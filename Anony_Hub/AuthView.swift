import SwiftUI

struct AuthView: View {
    @EnvironmentObject var auth: AuthViewModel
    @State private var isSignUp = false

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 8)

            Text("Welcome to AnonHub")
                .font(.system(size: 32, weight: .heavy))
                .multilineTextAlignment(.center)

            Text(isSignUp ? "Create an account" : "Sign in")
                .font(.headline)
                .foregroundStyle(.secondary)

            if isSignUp {
                SignUpForm()
            } else {
                SignInForm()
            }

            if let e = auth.error {
                Text(e)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }

            Button {
                withAnimation(.easeInOut) { isSignUp.toggle() }
            } label: {
                HStack(spacing: 6) {
                    Text(isSignUp ? "Already have an account?" : "New user?")
                    Text(isSignUp ? "Sign in" : "Sign up")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.top, 4)

            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Sign In
struct SignInForm: View {
    @EnvironmentObject var auth: AuthViewModel

    var body: some View {
        VStack(spacing: 12) {
            TextField("User Name", text: $auth.username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding()
                .background(.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))

            SecureField("Password", text: $auth.password)
                .padding()
                .background(.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))

            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) { auth.signIn() }
            } label: {
                Text("Sign in")
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 4)
        }
        .multilineTextAlignment(.center)
    }
}

// MARK: - Sign Up
struct SignUpForm: View {
    @EnvironmentObject var auth: AuthViewModel

    var body: some View {
        VStack(spacing: 12) {
            TextField("User Name (≥ 4 chars)", text: $auth.username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding()
                .background(.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))

            SecureField("Password (≥ 6 chars)", text: $auth.password)
                .padding()
                .background(.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))

            SecureField("Confirm password", text: $auth.confirmPassword)
                .padding()
                .background(.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))

            // Quick avatar picker (since username cannot be edited later)
            VStack(spacing: 6) {
                Text("Choose your avatar").font(.caption).foregroundStyle(.secondary)
                HStack(spacing: 14) {
                    ForEach(["a2","a3","a4"], id: \.self) { name in
                        Image(name)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 44, height: 44)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(auth.avatar == name ? Color.blue : .clear, lineWidth: 3)
                            )
                            .onTapGesture { auth.updateAvatar(name) }
                    }
                }
            }
            .padding(.top, 6)

            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) { auth.signUp() }
            } label: {
                Text("Sign up")
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 4)
        }
        .multilineTextAlignment(.center)
    }
}

#Preview {
    AuthView().environmentObject(AuthViewModel())
}

