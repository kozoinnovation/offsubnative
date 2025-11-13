import Foundation

struct Subscription: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var genre: String
    var service: String
    var plan: String
    var price: Double
    var paymentDay: Int
    var memo: String
    var createdAt: Date = Date()

    init(
        id: UUID = UUID(),
        genre: String,
        service: String,
        plan: String,
        price: Double,
        paymentDay: Int,
        memo: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.genre = genre.trimmingCharacters(in: .whitespacesAndNewlines)
        self.service = service.trimmingCharacters(in: .whitespacesAndNewlines)
        self.plan = plan.trimmingCharacters(in: .whitespacesAndNewlines)
        self.price = price
        self.paymentDay = paymentDay
        self.memo = memo.trimmingCharacters(in: .whitespacesAndNewlines)
        self.createdAt = createdAt
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case genre
        case service
        case plan
        case price
        case paymentDay
        case memo
        case createdAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        genre = try container.decodeIfPresent(String.self, forKey: .genre) ?? ""
        service = try container.decodeIfPresent(String.self, forKey: .service) ?? ""
        plan = try container.decodeIfPresent(String.self, forKey: .plan) ?? ""
        price = try container.decodeIfPresent(Double.self, forKey: .price) ?? 0
        paymentDay = try container.decodeIfPresent(Int.self, forKey: .paymentDay) ?? 1
        memo = try container.decodeIfPresent(String.self, forKey: .memo) ?? ""
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(genre, forKey: .genre)
        try container.encode(service, forKey: .service)
        try container.encode(plan, forKey: .plan)
        try container.encode(price, forKey: .price)
        try container.encode(paymentDay, forKey: .paymentDay)
        try container.encode(memo, forKey: .memo)
        try container.encode(createdAt, forKey: .createdAt)
    }

    static let example = Subscription(
        genre: "動画配信",
        service: "Sample Streaming",
        plan: "Premium",
        price: 1500,
        paymentDay: 15,
        memo: "家族と共有プラン"
    )
}

