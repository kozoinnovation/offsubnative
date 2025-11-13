import SwiftUI

struct SubscriptionFormView: View {
    enum Result {
        case cancel
        case save(Subscription)
    }

    @State private var genre: String
    @State private var service: String
    @State private var plan: String
    @State private var price: Double
    @State private var paymentDay: Int
    private let onComplete: (Result) -> Void
    private let editingID: UUID?
    private let createdAt: Date

    init(subscription: Subscription?, onComplete: @escaping (Result) -> Void) {
        _genre = State(initialValue: subscription?.genre ?? "")
        _service = State(initialValue: subscription?.service ?? "")
        _plan = State(initialValue: subscription?.plan ?? "")
        _price = State(initialValue: subscription?.price ?? 1000)
        _paymentDay = State(initialValue: subscription?.paymentDay ?? 1)
        self.onComplete = onComplete
        self.editingID = subscription?.id
        self.createdAt = subscription?.createdAt ?? Date()
    }

    var body: some View {
        Form {
            Section("サービス情報") {
                TextField("ジャンル（例: 動画、音楽）", text: $genre)
                TextField("サービス名", text: $service)
                TextField("プラン名", text: $plan)
            }

            Section("料金") {
                HStack {
                    Text("月額")
                    Spacer()
                    TextField("金額", value: $price, format: .number.precision(.fractionLength(0)))
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                }

                Stepper(value: $paymentDay, in: 1...31) {
                    Text("支払い日: 毎月\(paymentDay)日")
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("キャンセル") {
                    onComplete(.cancel)
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("保存", action: save)
                    .disabled(!isValid)
            }
        }
    }

    private var isValid: Bool {
        !service.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        price > 0
    }

    private func save() {
        let subscription = Subscription(
            id: editingID ?? UUID(),
            genre: genre,
            service: service,
            plan: plan,
            price: price,
            paymentDay: paymentDay,
            createdAt: createdAt
        )
        onComplete(.save(subscription))
    }
}

