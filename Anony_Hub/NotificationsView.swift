//
//  NotificationsView.swift
//  Anony_Hub
//
//  Created by Siva Paoren on 18/10/2568 BE.
//

import SwiftUI

struct NotificationsView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        List {
            if state.notifications.isEmpty {
                ContentUnavailableView(
                    "No notifications",
                    systemImage: "bell",
                    description: Text("Likes and comments will show up here.")
                )
            } else {
                ForEach(state.notifications) { n in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: n.kind == .like ? "heart.fill" : "text.bubble.fill")
                            .foregroundStyle(n.kind == .like ? .red : .blue)
                            .frame(width: 22)
                            .padding(.top, 2)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(n.message).font(.subheadline)
                            Text(n.createdAt, style: .relative)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        if !n.isRead {
                            Circle().fill(.blue).frame(width: 8, height: 8)
                        }
                    }
                    .swipeActions {
                        Button("Read") {
                            if let idx = state.notifications.firstIndex(where: { $0.id == n.id }) {
                                state.notifications[idx].isRead = true
                            }
                        }.tint(.blue)
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Notifications")
        .toolbar {
            if !state.notifications.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Mark all read") { state.markAllNotificationsRead() }
                }
            }
        }
        .onAppear { state.markAllNotificationsRead() } // clear badge when opening
    }
}
