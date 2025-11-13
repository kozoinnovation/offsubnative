import Foundation
import OSLog

@MainActor
final class SubscriptionStore: ObservableObject {
    @Published private(set) var subscriptions: [Subscription] = []

    private let fileURL: URL
    private let logger = Logger(subsystem: "com.offsub.native", category: "SubscriptionStore")

    init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            let appDirectory = directory.appendingPathComponent("Offsub", isDirectory: true)
            if !FileManager.default.fileExists(atPath: appDirectory.path) {
                try? FileManager.default.createDirectory(at: appDirectory, withIntermediateDirectories: true)
            }
            self.fileURL = appDirectory.appendingPathComponent("subscriptions.json")
        }
    }

    func load() async {
        do {
            let data = try Data(contentsOf: fileURL)
            let decoded = try JSONDecoder().decode([Subscription].self, from: data)
            subscriptions = decoded.sorted(by: sortingCriteria)
        } catch CocoaError.fileReadNoSuchFile {
            subscriptions = []
        } catch {
            logger.error("読み込みに失敗: \(error.localizedDescription, privacy: .public)")
            subscriptions = []
        }
    }

    func persist() async {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(subscriptions.sorted(by: sortingCriteria))
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            logger.error("保存に失敗: \(error.localizedDescription, privacy: .public)")
        }
    }

    func add(_ subscription: Subscription) {
        subscriptions.append(subscription)
        subscriptions.sort(by: sortingCriteria)
    }

    func update(_ subscription: Subscription) {
        guard let index = subscriptions.firstIndex(where: { $0.id == subscription.id }) else { return }
        subscriptions[index] = subscription
        subscriptions.sort(by: sortingCriteria)
    }

    func delete(_ subscription: Subscription) {
        subscriptions.removeAll { $0.id == subscription.id }
    }

    func totalMonthlyAmount(for list: [Subscription]? = nil) -> Double {
        let source = list ?? subscriptions
        return source.reduce(0) { $0 + $1.price }
    }

    func totalAnnualAmount(for list: [Subscription]? = nil) -> Double {
        totalMonthlyAmount(for: list) * 12
    }

    func genreBreakdown(for list: [Subscription]? = nil) -> [GenreTotal] {
        let source = list ?? subscriptions
        return Dictionary(grouping: source, by: { $0.genre.isEmpty ? "その他" : $0.genre })
            .map { key, value in
                GenreTotal(genre: key, total: value.reduce(0) { $0 + $1.price })
            }
            .sorted { $0.total > $1.total }
    }

    func topSubscriptions(from list: [Subscription]? = nil, limit: Int = 3) -> [SubscriptionShare] {
        let source = list ?? subscriptions
        let total = totalMonthlyAmount(for: source)
        guard total > 0 else { return [] }
        return source
            .sorted(by: { $0.price > $1.price })
            .prefix(limit)
            .map { subscription in
                SubscriptionShare(subscription: subscription, percentage: subscription.price / total)
            }
    }

    func sortedSubscriptions() -> [Subscription] {
        subscriptions.sorted(by: sortingCriteria)
    }

    func availableGenres() -> [String] {
        let genres = subscriptions
            .map { $0.genre.isEmpty ? "その他" : $0.genre }
        return Array(Set(genres)).sorted()
    }

    private func sortingCriteria(_ lhs: Subscription, _ rhs: Subscription) -> Bool {
        if lhs.price == rhs.price {
            return lhs.createdAt > rhs.createdAt
        }
        return lhs.price > rhs.price
    }
}

struct GenreTotal: Identifiable, Codable {
    var id: String { genre }
    let genre: String
    let total: Double
}

struct SubscriptionShare: Identifiable {
    var id: UUID { subscription.id }
    let subscription: Subscription
    let percentage: Double
}

