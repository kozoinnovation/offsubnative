import SwiftUI
import Charts

struct ContentView: View {
    @EnvironmentObject private var store: SubscriptionStore
    @EnvironmentObject private var notifications: NotificationManager
    @Environment(\.scenePhase) private var scenePhase

    @State private var showsForm = false
    @State private var editingSubscription: Subscription?
    @State private var searchText = ""
    @State private var selectedGenre: String = "すべて"
    @AppStorage("offsub.usesSystemAppearance") private var usesSystemAppearance = true
    @AppStorage("offsub.prefersDarkMode") private var prefersDarkMode = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    totalsSection
                    if !genreBreakdown.isEmpty {
                        GenreBreakdownView(genreTotals: genreBreakdown)
                    }
                    if !topSubscriptions.isEmpty {
                        topSubscriptionsSection
                    }
                    subscriptionsSection
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .navigationTitle("OFFSUB")
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Menu {
                        Toggle("システム設定を使用", isOn: $usesSystemAppearance)
                        Toggle("ダークモード", isOn: $prefersDarkMode)
                            .disabled(usesSystemAppearance)
                    } label: {
                        Label("外観", systemImage: "circle.lefthalf.filled")
                    }

                    Button {
                        Task {
                            if notifications.permissionGranted {
                                await notifications.sendTestNotification()
                            } else {
                                let granted = await notifications.requestPermission()
                                if granted {
                                    await notifications.sendTestNotification()
                                }
                            }
                        }
                    } label: {
                        Label("テスト通知", systemImage: notifications.permissionGranted ? "bell.badge" : "bell.slash")
                    }

                    Button {
                        Task {
                            let granted = await notifications.requestPermission()
                            if granted {
                                await notifications.configure(with: store.subscriptions)
                            }
                        }
                    } label: {
                        Label("通知を設定", systemImage: notifications.permissionGranted ? "bell.fill" : "bell")
                    }

                    Button {
                        editingSubscription = nil
                        showsForm = true
                    } label: {
                        Label("追加", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showsForm) {
                NavigationStack {
                    SubscriptionFormView(subscription: editingSubscription) { result in
                        switch result {
                        case .cancel:
                            break
                        case .save(let subscription):
                            if let _ = editingSubscription {
                                store.update(subscription)
                            } else {
                                store.add(subscription)
                            }
                        }
                        showsForm = false
                        editingSubscription = nil
                    }
                    .navigationTitle(editingSubscription == nil ? "サブスクを追加" : "サブスクを編集")
                    .navigationBarTitleDisplayMode(.inline)
                    .presentationDetents([.large, .medium])
                }
            }
        }
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "サービス名・プラン・メモを検索"
        )
        .onChange(of: scenePhase) { phase in
            guard phase == .active else { return }
            Task {
                await store.load()
                await notifications.configure(with: store.subscriptions)
            }
        }
    }

    private var totalsSection: some View {
        VStack(spacing: 12) {
            SummaryCard(title: "月額合計", value: store.totalMonthlyAmount(), accentColor: .blue)
            SummaryCard(title: "年額合計", value: store.totalAnnualAmount(), accentColor: .green)
        }
        .padding(.top, 24)
    }

    private var topSubscriptionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("上位サブスク")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            VStack(spacing: 16) {
                ForEach(store.topSubscriptions()) { share in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(share.subscription.service)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                Text(share.subscription.plan)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(share.subscription.price.yenString)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                Text("\(Int((share.percentage * 100).rounded()))%")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        ProgressView(value: share.percentage)
                            .tint(.primary)
                    }
                }
            }
            .padding()
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var subscriptionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if store.sortedSubscriptions().isEmpty {
                VStack(spacing: 16) {
                    Text("まだサブスクが登録されていません")
                        .foregroundStyle(.secondary)
                    Button {
                        editingSubscription = nil
                        showsForm = true
                    } label: {
                        Label("最初のサブスクを追加", systemImage: "plus.circle")
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            } else {
                Text("サブスク一覧")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)

                VStack(spacing: 12) {
                    ForEach(store.sortedSubscriptions()) { subscription in
                        SubscriptionRow(subscription: subscription) {
                            editingSubscription = subscription
                            showsForm = true
                        } onDelete: {
                            delete(subscription)
                        }
                    }
                }
            }
        }
    }

    private func delete(_ subscription: Subscription) {
        store.delete(subscription)
    }
}

private struct SummaryCard: View {
    let title: String
    let value: Double
    let accentColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
            Text(value.yenString)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(accentColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct SubscriptionRow: View {
    let subscription: Subscription
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(subscription.service)
                        .font(.headline)
                    Text(subscription.plan)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(subscription.price.yenString)
                    .font(.title3)
                    .fontWeight(.semibold)
            }

            HStack {
                Label(subscription.genre.isEmpty ? "その他" : subscription.genre, systemImage: "tag")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer()
                Label("毎月\(subscription.paymentDay)日", systemImage: "calendar")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 12) {
                Button("編集") { onEdit() }
                    .buttonStyle(.bordered)
                Button("削除", role: .destructive) { onDelete() }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
            }
        }
        .padding()
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

