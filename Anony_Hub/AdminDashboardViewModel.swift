//
//  AdminDashboardViewModel.swift
//  Anony_Hub
//
//  Created by Siva Paoren on 19/10/2568 BE.
//

import Foundation

@MainActor
final class AdminDashboardViewModel: ObservableObject {
    @Published var reports: [LocalStore.Report] = LocalStore.loadReports()

    func refresh() { reports = LocalStore.loadReports() }

    func setStatus(_ id: UUID, status: String) {
        var arr = LocalStore.loadReports()
        if let i = arr.firstIndex(where: {$0.id == id}) {
            arr[i].status = status
            LocalStore.saveReports(arr)
            reports = arr
        }
    }

    // Optional: delete post/comment locally (demo)
    func deletePost(roomId: UUID, postId: UUID) {
        var posts = LocalStore.loadPosts()
        posts.removeAll { $0.id == postId && $0.roomId == roomId }
        LocalStore.savePosts(posts)
    }

    func deleteComment(roomId: UUID, postId: UUID, commentId: UUID) {
        var posts = LocalStore.loadPosts()
        if let p = posts.firstIndex(where: {$0.id==postId && $0.roomId==roomId}) {
            posts[p].comments.removeAll { $0.id == commentId }
            LocalStore.savePosts(posts)
        }
    }
}
