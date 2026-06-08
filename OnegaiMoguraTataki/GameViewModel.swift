import Foundation
import UIKit

struct GameFeedback: Identifiable, Equatable {
    let id = UUID()
    let holeIndex: Int
    let text: String
    let isPositive: Bool
}

@MainActor
final class GameViewModel: ObservableObject {
    @Published private(set) var moles: [ActiveMole?] = Array(repeating: nil, count: 6)
    @Published private(set) var remainingTime: TimeInterval
    @Published private(set) var score = 0
    @Published private(set) var combo = 0
    @Published private(set) var maxCombo = 0
    @Published private(set) var misses = 0
    @Published var feedback: GameFeedback?
    @Published private(set) var result: GameResult?

    let stage: Stage

    private let appModel: AppModel
    private var elapsed: TimeInterval = 0
    private var spawnCountdown: TimeInterval = 0.3
    private var feedbackExpiresAt: TimeInterval = 0

    init(stage: Stage, appModel: AppModel) {
        self.stage = stage
        self.appModel = appModel
        remainingTime = TimeInterval(stage.timeLimit)
    }

    var missionText: String {
        let activeKinds = moles.compactMap(\.?.kind)
        if activeKinds.contains(.help) {
            return MoleKind.help.instruction
        }
        if let sign = activeKinds.first(where: { $0 == .signTap || $0 == .signDontTap || $0 == .signWait }) {
            return sign.instruction
        }
        if activeKinds.contains(.sleeping) {
            return MoleKind.sleeping.instruction
        }
        return "でてきたモグラをよくみてね"
    }

    func tick(delta: TimeInterval) {
        guard result == nil else { return }

        elapsed += delta
        remainingTime = max(0, TimeInterval(stage.timeLimit) - elapsed)

        if feedback != nil && elapsed >= feedbackExpiresAt {
            feedback = nil
        }

        handleExpiredMoles()

        spawnCountdown -= delta
        if spawnCountdown <= 0 {
            spawnMoles()
            spawnCountdown = stage.spawnInterval
        }

        if remainingTime <= 0 {
            finish()
        }
    }

    func tap(holeIndex: Int) {
        guard result == nil, let mole = moles[safe: holeIndex] ?? nil else { return }

        switch mole.kind {
        case .normal, .angry, .signTap:
            succeed(mole, message: "+\(mole.kind.score)")
        case .help:
            fail(mole)
        case .sleeping, .signDontTap, .signWait:
            fail(mole)
        }
    }

    func hold(holeIndex: Int) {
        guard result == nil, let mole = moles[safe: holeIndex] ?? nil else { return }

        if mole.kind.needsHold {
            succeed(mole, message: "+\(mole.kind.score)")
        } else if mole.kind.succeedsByWaiting {
            fail(mole)
        } else {
            fail(mole)
        }
    }

    func finish() {
        guard result == nil else { return }
        let saved = appModel.saveScore(score, for: stage)
        result = GameResult(
            stage: stage,
            score: score,
            bestScore: saved.best,
            previousBest: saved.previous,
            misses: misses,
            maxCombo: maxCombo
        )
    }

    private func handleExpiredMoles() {
        for index in moles.indices {
            guard let mole = moles[index], mole.expiresAt <= elapsed else { continue }
            if mole.kind.succeedsByWaiting {
                succeed(mole, message: "+\(mole.kind.score)")
            } else {
                moles[index] = nil
                combo = 0
            }
        }
    }

    private func spawnMoles() {
        let current = moles.compactMap { $0 }.count
        guard current < stage.maxSimultaneousMoles else { return }

        let availableHoles = moles.indices.filter { moles[$0] == nil }.shuffled()
        guard !availableHoles.isEmpty else { return }

        let room = min(stage.maxSimultaneousMoles - current, availableHoles.count)
        let count = max(1, Int.random(in: 1...room))
        for hole in availableHoles.prefix(count) {
            let kind = weightedRandomKind()
            moles[hole] = ActiveMole(
                kind: kind,
                holeIndex: hole,
                spawnedAt: elapsed,
                expiresAt: elapsed + kind.duration
            )
        }
    }

    private func weightedRandomKind() -> MoleKind {
        var pool = stage.allowedMoles
        if stage.allowedMoles.contains(.normal) {
            pool.append(contentsOf: [.normal, .normal])
        }
        return pool.randomElement() ?? .normal
    }

    private func succeed(_ mole: ActiveMole, message: String) {
        moles[mole.holeIndex] = nil
        score += mole.kind.score
        combo += 1
        maxCombo = max(maxCombo, combo)
        feedback = GameFeedback(holeIndex: mole.holeIndex, text: message, isPositive: true)
        feedbackExpiresAt = elapsed + 0.6
        AudioManager.shared.playSuccess()
        playHaptic(success: true)
    }

    private func fail(_ mole: ActiveMole) {
        moles[mole.holeIndex] = nil
        score = max(0, score - 10)
        combo = 0
        misses += 1
        feedback = GameFeedback(holeIndex: mole.holeIndex, text: "-10", isPositive: false)
        feedbackExpiresAt = elapsed + 0.55
        AudioManager.shared.playMiss()
        playHaptic(success: false)
    }

    private func playHaptic(success: Bool) {
        guard appModel.vibrationEnabled else { return }
        let style: UIImpactFeedbackGenerator.FeedbackStyle = success ? .light : .medium
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}

private extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
