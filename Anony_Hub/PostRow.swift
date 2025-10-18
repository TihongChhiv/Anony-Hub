//
//  PostRow.swift
//  Anony_Hub
//
//  Created by Siva Paoren on 18/10/2568 BE.
//

import SwiftUI

struct PostRow: View {
    @EnvironmentObject var state: AppState
    @Binding var post: Post

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                Image(post.profileImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 36, height: 36)
                    .clipShape(Circle())

                Text(post.author)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Spacer()

                Image(systemName: "ellipsis")
                    .foregroundStyle(.secondary)
            }

            // Post text (one or two lines for the list row)
            Text(post.text)
                .font(.body)
                .foregroundColor(.primary)
                .lineLimit(3)

            // Actions
            HStack(spacing: 24) {
                Button {
                    state.toggleLike(on: post.id, actor: state.username)
                } label: {
                    Label("\(post.likes)", systemImage: post.liked ? "heart.fill" : "heart")
                        .foregroundStyle(post.liked ? .red : .secondary)
                }
                .buttonStyle(.plain)

                Label("\(post.comments.count)", systemImage: "text.bubble")
                    .foregroundStyle(.secondary)
            }
            .font(.caption)
        }
        .padding(.vertical, 8)
    }
}
