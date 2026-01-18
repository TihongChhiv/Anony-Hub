//
//  AdminDashboardView.swift
//  Anony_Hub
//
//  Created by Siva Paoren on 19/10/2568 BE.
//

import SwiftUI

struct AdminDashboardView: View {
    @EnvironmentObject var auth: AuthViewModel
    @StateObject private var vm = AdminDashboardViewModel()

    var body: some View {
        List {
            Section("Admin") {
                HStack {
                    Text("Logged as")
                    Spacer()
                    Text(auth.username).bold()
                    if auth.isAdmin { Text("Admin").font(.caption).padding(4).background(Color.green.opacity(0.2)).clipShape(Capsule()) }
                }
            }

            Section("Reports") {
                if vm.reports.isEmpty {
                    ContentUnavailableView("No reports", systemImage: "checkmark.seal", description: Text("All clear."))
                } else {
                    ForEach(vm.reports) { r in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(r.type.capitalized).font(.caption)
                                    .padding(.horizontal, 6).padding(.vertical, 2)
                                    .background(r.type == "post" ? Color.orange.opacity(0.2) : Color.blue.opacity(0.2))
                                    .clipShape(Capsule())
                                Spacer()
                                Text(r.createdAt, style: .time).font(.caption2).foregroundStyle(.secondary)
                            }
                            Text("Room: \(r.roomId.uuidString.prefix(6))… • Post: \(r.postId.uuidString.prefix(6))…\(r.commentId != nil ? " • Comment: \(r.commentId!.uuidString.prefix(6))…" : "")")
                                .font(.caption2).foregroundStyle(.secondary)
                            if !r.reason.isEmpty { Text("Reason: \(r.reason)").font(.subheadline) }

                            HStack(spacing: 8) {
                                Button("Ignore") { vm.setStatus(r.id, status: "ignored") }.buttonStyle(.bordered)
                                Button("Actioned") { vm.setStatus(r.id, status: "actioned") }.buttonStyle(.borderedProminent)
                                Button(role: .destructive) { // demo delete
                                    if r.type == "post" { vm.deletePost(roomId: r.roomId, postId: r.postId) }
                                    else if let cid = r.commentId { vm.deleteComment(roomId: r.roomId, postId: r.postId, commentId: cid) }
                                    vm.setStatus(r.id, status: "actioned")
                                } label: { Label("Delete", systemImage: "trash") }
                            }.font(.caption)
                        }
                        .padding(.vertical, 6)
                    }
                }
            }
        }
        .navigationTitle("Admin Dashboard")
        .onAppear { vm.refresh() }
    }
}
