import SwiftUI

struct NotificationsView: View {
    @ObservedObject var feedVM: FeedViewModel

    var body: some View {
        List {
            ForEach(feedVM.notifications) { n in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: n.kind == .like ? "heart.fill" : "text.bubble.fill")
                        .foregroundStyle(n.kind == .like ? .red : .blue)
                        .frame(width: 22)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(n.kind == .like ? "Like" : "Comment")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text("\(n.actorName): \(n.postSnippet)")
                            .font(.body)
                    }

                    Spacer()
                }
                .padding(.vertical, 4)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Notifications")
        .onAppear { feedVM.markAllRead() }
    }
}

#Preview {
    NotificationsView(feedVM: FeedViewModel())
}
