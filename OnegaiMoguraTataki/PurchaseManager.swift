import Foundation
import StoreKit

enum PurchaseState: Equatable {
    case idle
    case loading
    case purchasing
    case restoring
    case purchased
    case unavailable(String)
    case failed(String)

    var message: String? {
        switch self {
        case .idle, .loading, .purchasing, .restoring, .purchased:
            return nil
        case .unavailable(let message), .failed(let message):
            return message
        }
    }
}

@MainActor
final class PurchaseManager: ObservableObject {
    static let fullUnlockProductID = "com.hiranumashuya.onegaimoguratataki.fullunlock"

    @Published private(set) var fullUnlockProduct: Product?
    @Published private(set) var state: PurchaseState = .idle
    @Published private(set) var hasFullUnlock = false

    private var transactionUpdatesTask: Task<Void, Never>?

    var displayPrice: String {
        fullUnlockProduct?.displayPrice ?? "300円"
    }

    var canPurchase: Bool {
        fullUnlockProduct != nil && state != .loading && state != .purchasing && state != .restoring
    }

    init() {
        transactionUpdatesTask = listenForTransactionUpdates()
    }

    deinit {
        transactionUpdatesTask?.cancel()
    }

    func prepare() async {
        state = .loading
        await refreshEntitlements()
        await loadProducts()
        if hasFullUnlock {
            state = .purchased
        } else if fullUnlockProduct == nil {
            state = .unavailable("購入情報を読み込めません。通信状態か商品設定を確認してください。")
        } else {
            state = .idle
        }
    }

    func purchaseFullUnlock() async {
        guard let product = fullUnlockProduct else {
            state = .unavailable("購入情報を読み込めません。あとでもう一度お試しください。")
            return
        }

        state = .purchasing
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await updateEntitlement(for: transaction)
                await transaction.finish()
                state = hasFullUnlock ? .purchased : .idle
            case .userCancelled:
                state = .idle
            case .pending:
                state = .failed("購入の承認待ちです。完了すると自動で反映されます。")
            @unknown default:
                state = .failed("購入を完了できませんでした。")
            }
        } catch {
            state = .failed("購入を完了できませんでした。時間をおいて再度お試しください。")
        }
    }

    func restorePurchases() async {
        state = .restoring
        do {
            try await AppStore.sync()
            await refreshEntitlements()
            state = hasFullUnlock ? .purchased : .failed("復元できる購入が見つかりませんでした。")
        } catch {
            state = .failed("購入の復元に失敗しました。")
        }
    }

    func refreshEntitlements() async {
        var unlocked = false
        for await result in Transaction.currentEntitlements {
            guard let transaction = try? checkVerified(result) else { continue }
            if transaction.productID == Self.fullUnlockProductID, transaction.revocationDate == nil {
                unlocked = true
            }
        }
        hasFullUnlock = unlocked
    }

    private func loadProducts() async {
        do {
            let products = try await Product.products(for: [Self.fullUnlockProductID])
            fullUnlockProduct = products.first(where: { $0.id == Self.fullUnlockProductID })
        } catch {
            fullUnlockProduct = nil
        }
    }

    private func listenForTransactionUpdates() -> Task<Void, Never> {
        Task { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }
                guard let transaction = try? self.checkVerified(result) else { continue }
                await self.updateEntitlement(for: transaction)
                await transaction.finish()
            }
        }
    }

    private func updateEntitlement(for transaction: Transaction) async {
        guard transaction.productID == Self.fullUnlockProductID else { return }
        hasFullUnlock = transaction.revocationDate == nil
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let safe):
            return safe
        case .unverified:
            throw StoreKitError.notEntitled
        }
    }
}
