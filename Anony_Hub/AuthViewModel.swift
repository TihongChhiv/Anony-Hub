//
//  AuthViewModel.swift
//  Anony_Hub
//
//  Created by Siva Paoren on 19/10/2568 BE.
//

import Foundation
import Combine
import CryptoKit

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var username = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var error: String?

    // session
    @Published var isLoggedIn = false
    @Published var isAdmin = false
    @Published var avatar = "a2"

    private var cancellables = Set<AnyCancellable>()

    init() {
        // restore session
        if let u = LocalStore.currentUsername(),
           let me = LocalStore.allAccounts().first(where: {$0.username==u}) {
            self.username = me.username
            self.isAdmin = me.isAdmin
            self.avatar = me.avatar
            self.isLoggedIn = true
        }
    }

    // MARK: - Helpers
    private func hash(_ s: String) -> String {
        let d = SHA256.hash(data: s.data(using: .utf8)!)
        return d.map { String(format: "%02x", $0) }.joined()
    }

    // MARK: - Actions
    func signUp() {
        username = username.trimmingCharacters(in: .whitespaces)
        guard !username.isEmpty, username.count >= 4 else { error = "Username must be ≥ 4 characters."; return }
        guard !password.isEmpty, password.count >= 6 else { error = "Password must be ≥ 6 characters."; return }
        guard password == confirmPassword else { error = "Passwords do not match."; return }

        var accounts = LocalStore.allAccounts()
        guard !accounts.contains(where: {$0.username.lowercased() == username.lowercased()}) else {
            error = "Username already exists."
            return
        }
        let acct = LocalStore.Account(
            username: username,
            passwordHash: hash(password),
            isAdmin: false,
            avatar: avatar,
            createdAt: Date()
        )
        accounts.append(acct)
        LocalStore.saveAccounts(accounts)
        LocalStore.setCurrent(username: username)
        isLoggedIn = true
        isAdmin = false
        error = nil
    }

    func signIn() {
        username = username.trimmingCharacters(in: .whitespaces)
        guard !username.isEmpty, !password.isEmpty else { error = "Please fill all fields."; return }
        let accounts = LocalStore.allAccounts()
        guard let acct = accounts.first(where: {$0.username.lowercased() == username.lowercased()}) else {
            error = "Account not found."; return
        }
        guard acct.passwordHash == hash(password) else {
            error = "Incorrect password."; return
        }
        LocalStore.setCurrent(username: acct.username)
        isLoggedIn = true
        isAdmin = acct.isAdmin
        avatar = acct.avatar
        error = nil
    }

    func signOut() {
        LocalStore.setCurrent(username: nil)
        isLoggedIn = false
        isAdmin = false
    }

    // Admin helper: make someone admin locally (call from Admin dashboard)
    func setAdmin(username: String, admin: Bool) {
        var arr = LocalStore.allAccounts()
        guard let idx = arr.firstIndex(where: {$0.username == username}) else { return }
        arr[idx].isAdmin = admin
        LocalStore.saveAccounts(arr)
        if username == self.username { self.isAdmin = admin }
    }

    func updateAvatar(_ name: String) {
        avatar = name
        guard let me = LocalStore.currentUsername() else { return }
        var arr = LocalStore.allAccounts()
        if let i = arr.firstIndex(where: {$0.username==me}) {
            arr[i].avatar = name
            LocalStore.saveAccounts(arr)
        }
    }
}
