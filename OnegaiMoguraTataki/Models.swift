import Foundation
import SwiftUI

enum AppRoute: Equatable {
    case title
    case tutorial
    case modeSelect
    case stageSelect(GameMode)
    case game(Stage)
    case result(GameResult)
    case settings
    case parentGate
    case parentInfo
}

enum GameMode: String, CaseIterable, Identifiable {
    case easy
    case normal
    case challenge

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy: "かんたん"
        case .normal: "ふつう"
        case .challenge: "むずかしい"
        }
    }

    var subtitle: String {
        switch self {
        case .easy: "ゆっくりあそぶ"
        case .normal: "よんでえらぶ"
        case .challenge: "はやくてむずかしい"
        }
    }

    var duration: Int {
        switch self {
        case .easy: 30
        case .normal: 45
        case .challenge: 60
        }
    }

    var isPremium: Bool {
        self != .easy
    }
}

enum MoleKind: String, CaseIterable, Identifiable {
    case normal
    case angry
    case sleeping
    case signTap
    case signDontTap
    case signWait
    case help

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .normal: "ふつうのモグラ"
        case .angry: "おこりモグラ"
        case .sleeping: "ねてるモグラ"
        case .signTap: "たたいてモグラ"
        case .signDontTap: "たたかないでモグラ"
        case .signWait: "まってモグラ"
        case .help: "たすけてモグラ"
        }
    }

    var assetName: String {
        switch self {
        case .normal: "mole_normal"
        case .angry: "mole_angry"
        case .sleeping: "mole_sleeping"
        case .signTap: "mole_sign"
        case .signDontTap: "mole_stop"
        case .signWait: "mole_sign"
        case .help: "mole_help"
        }
    }

    var instruction: String {
        switch self {
        case .normal: "モグラをたたこう！"
        case .angry: "すばやくたたこう！"
        case .sleeping: "ねてるよ。たたかないでね"
        case .signTap: "たたいて！"
        case .signDontTap: "たたかないで！"
        case .signWait: "3びょうまって！"
        case .help: "たすけて！ながくおしてね"
        }
    }

    var score: Int {
        switch self {
        case .normal: 10
        case .angry: 20
        case .sleeping: 20
        case .signTap, .signDontTap, .signWait: 30
        case .help: 30
        }
    }

    var duration: TimeInterval {
        switch self {
        case .angry: 1.25
        case .normal, .signTap, .signDontTap, .help: 2.2
        case .sleeping: 2.7
        case .signWait: 3.1
        }
    }

    var succeedsByWaiting: Bool {
        self == .sleeping || self == .signDontTap || self == .signWait
    }

    var needsHold: Bool {
        self == .help
    }
}

struct Stage: Identifiable, Hashable {
    let id: String
    let number: Int
    let name: String
    let mode: GameMode
    let world: String
    let isFree: Bool
    let allowedMoles: [MoleKind]
    let spawnInterval: TimeInterval
    let maxSimultaneousMoles: Int
    let clearScore: Int

    var timeLimit: Int { mode.duration }
}

extension Stage {
    static let catalog: [Stage] = [
        Stage(
            id: "stage_001",
            number: 1,
            name: "はじめてのモグラ",
            mode: .easy,
            world: "草原",
            isFree: true,
            allowedMoles: [.normal],
            spawnInterval: 1.55,
            maxSimultaneousMoles: 1,
            clearScore: 120
        ),
        Stage(
            id: "stage_002",
            number: 2,
            name: "ねてるこはまつ",
            mode: .easy,
            world: "草原",
            isFree: true,
            allowedMoles: [.normal, .sleeping],
            spawnInterval: 1.45,
            maxSimultaneousMoles: 1,
            clearScore: 160
        ),
        Stage(
            id: "stage_003",
            number: 3,
            name: "おねがいをよむ",
            mode: .easy,
            world: "花畑",
            isFree: true,
            allowedMoles: [.normal, .signTap, .signDontTap],
            spawnInterval: 1.35,
            maxSimultaneousMoles: 2,
            clearScore: 210
        ),
        Stage(
            id: "stage_004",
            number: 4,
            name: "たすけてあげよう",
            mode: .easy,
            world: "公園",
            isFree: true,
            allowedMoles: [.normal, .help],
            spawnInterval: 1.25,
            maxSimultaneousMoles: 2,
            clearScore: 240
        ),
        Stage(
            id: "stage_005",
            number: 5,
            name: "ぜんぶおねがい",
            mode: .easy,
            world: "花畑",
            isFree: true,
            allowedMoles: [.normal, .sleeping, .signTap, .signDontTap, .help],
            spawnInterval: 1.15,
            maxSimultaneousMoles: 2,
            clearScore: 300
        ),
        Stage(
            id: "stage_006",
            number: 6,
            name: "はやくよむ",
            mode: .normal,
            world: "森",
            isFree: false,
            allowedMoles: [.normal, .sleeping, .signTap, .signDontTap, .help],
            spawnInterval: 1.15,
            maxSimultaneousMoles: 2,
            clearScore: 330
        ),
        Stage(
            id: "stage_007",
            number: 7,
            name: "3びょうまって",
            mode: .normal,
            world: "森",
            isFree: false,
            allowedMoles: [.normal, .angry, .sleeping, .signWait, .help],
            spawnInterval: 1.05,
            maxSimultaneousMoles: 2,
            clearScore: 430
        ),
        Stage(
            id: "stage_008",
            number: 8,
            name: "おねがいラッシュ",
            mode: .normal,
            world: "夜の草原",
            isFree: false,
            allowedMoles: [.normal, .angry, .sleeping, .signTap, .signDontTap, .signWait, .help],
            spawnInterval: 0.95,
            maxSimultaneousMoles: 3,
            clearScore: 560
        ),
        Stage(
            id: "stage_009",
            number: 9,
            name: "スピードひろば",
            mode: .challenge,
            world: "夜の草原",
            isFree: false,
            allowedMoles: [.normal, .angry, .sleeping, .signTap, .signDontTap, .signWait, .help],
            spawnInterval: 0.82,
            maxSimultaneousMoles: 3,
            clearScore: 720
        ),
        Stage(
            id: "stage_010",
            number: 10,
            name: "ボスのにわ",
            mode: .challenge,
            world: "夜の草原",
            isFree: false,
            allowedMoles: [.normal, .angry, .sleeping, .signTap, .signDontTap, .signWait, .help],
            spawnInterval: 0.72,
            maxSimultaneousMoles: 3,
            clearScore: 880
        )
    ]

    static func stages(for mode: GameMode) -> [Stage] {
        catalog.filter { $0.mode == mode }
    }
}

struct ActiveMole: Identifiable, Equatable {
    let id = UUID()
    let kind: MoleKind
    let holeIndex: Int
    let spawnedAt: TimeInterval
    let expiresAt: TimeInterval
}

struct GameResult: Equatable {
    let stage: Stage
    let score: Int
    let bestScore: Int
    let previousBest: Int
    let misses: Int
    let maxCombo: Int

    var isNewRecord: Bool {
        score > previousBest
    }

    var stars: Int {
        if misses == 0 && score >= stage.clearScore {
            return 3
        }
        if score >= stage.clearScore {
            return 2
        }
        return 1
    }

    var rewardTitle: String {
        if isNewRecord {
            return "しんきろく！"
        }
        switch stars {
        case 3: return "パーフェクト！"
        case 2: return "よくできました！"
        default: return "がんばったね！"
        }
    }

    var rewardMessage: String {
        if misses == 0 && score > 0 {
            return "ミスなしで、とてもていねいにできたよ。"
        }
        if maxCombo >= 8 {
            return "コンボがつながったね。すごい集中力！"
        }
        if score >= stage.clearScore {
            return "ステージクリア。つぎのおねがいも見てみよう。"
        }
        return "もういちどあそぶと、もっと星がふえるよ。"
    }

    var stampText: String {
        switch stars {
        case 3: return "たいへんよくできました"
        case 2: return "よくできました"
        default: return "ナイスチャレンジ"
        }
    }
}

@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var isFullUnlocked: Bool
    @Published private(set) var purchaseState: PurchaseState = .idle
    @Published private(set) var purchaseDisplayPrice = "300円"
    @Published var bgmEnabled: Bool {
        didSet {
            defaults.set(bgmEnabled, forKey: Keys.bgm)
            AudioManager.shared.configure(bgmEnabled: bgmEnabled, soundEffectsEnabled: soundEffectsEnabled)
        }
    }
    @Published var soundEffectsEnabled: Bool {
        didSet {
            defaults.set(soundEffectsEnabled, forKey: Keys.soundEffects)
            AudioManager.shared.configure(bgmEnabled: bgmEnabled, soundEffectsEnabled: soundEffectsEnabled)
        }
    }
    @Published var vibrationEnabled: Bool {
        didSet { defaults.set(vibrationEnabled, forKey: Keys.vibration) }
    }
    @Published var tutorialCompleted: Bool {
        didSet { defaults.set(tutorialCompleted, forKey: Keys.tutorialCompleted) }
    }

    private let defaults = UserDefaults.standard
    private let purchaseManager = PurchaseManager()
    private var purchaseObservationTask: Task<Void, Never>?

    init() {
        isFullUnlocked = defaults.bool(forKey: Keys.fullUnlockedCache)
        bgmEnabled = defaults.object(forKey: Keys.bgm) as? Bool ?? true
        soundEffectsEnabled = defaults.object(forKey: Keys.soundEffects) as? Bool ?? true
        vibrationEnabled = defaults.object(forKey: Keys.vibration) as? Bool ?? true
        tutorialCompleted = defaults.bool(forKey: Keys.tutorialCompleted)
        AudioManager.shared.configure(bgmEnabled: bgmEnabled, soundEffectsEnabled: soundEffectsEnabled)
        observePurchases()
        Task {
            await purchaseManager.prepare()
            syncPurchaseState()
        }
    }

    deinit {
        purchaseObservationTask?.cancel()
    }

    func purchaseFullGame() async {
        await purchaseManager.purchaseFullUnlock()
        syncPurchaseState()
    }

    func restorePurchases() async {
        await purchaseManager.restorePurchases()
        syncPurchaseState()
    }

    func refreshPurchases() async {
        await purchaseManager.prepare()
        syncPurchaseState()
    }

    func bestScore(for stage: Stage) -> Int {
        defaults.integer(forKey: Keys.bestScorePrefix + stage.id)
    }

    func saveScore(_ score: Int, for stage: Stage) -> (previous: Int, best: Int) {
        let key = Keys.bestScorePrefix + stage.id
        let previous = defaults.integer(forKey: key)
        let best = max(previous, score)
        defaults.set(best, forKey: key)
        return (previous, best)
    }

    func isPlayable(_ stage: Stage) -> Bool {
        stage.isFree || isFullUnlocked
    }

    private func observePurchases() {
        purchaseObservationTask = Task { @MainActor [weak self] in
            guard let self else { return }
            for await _ in self.purchaseManager.$hasFullUnlock.values {
                self.syncPurchaseState()
            }
        }
    }

    private func syncPurchaseState() {
        isFullUnlocked = purchaseManager.hasFullUnlock
        defaults.set(isFullUnlocked, forKey: Keys.fullUnlockedCache)
        purchaseState = purchaseManager.state
        purchaseDisplayPrice = purchaseManager.displayPrice
    }
}

private enum Keys {
    static let fullUnlockedCache = "isFullUnlockedCache"
    static let bgm = "settings.bgm"
    static let soundEffects = "settings.soundEffects"
    static let vibration = "settings.vibration"
    static let tutorialCompleted = "tutorialCompleted"
    static let bestScorePrefix = "bestScore."
}
