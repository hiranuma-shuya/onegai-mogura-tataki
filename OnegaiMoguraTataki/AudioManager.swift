import AVFoundation
import Foundation

enum BGMScene {
    case menu
    case game
    case result
}

@MainActor
final class AudioManager {
    static let shared = AudioManager()

    private var menuPlayer: AVAudioPlayer?
    private var gamePlayer: AVAudioPlayer?
    private var resultPlayer: AVAudioPlayer?
    private var successPlayer: AVAudioPlayer?
    private var missPlayer: AVAudioPlayer?
    private var currentScene: BGMScene = .menu
    private var bgmEnabled = true
    private var soundEffectsEnabled = true

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)

        menuPlayer = makeBGMPlayer(named: "menu_loop", volume: 0.18)
        gamePlayer = makeBGMPlayer(named: "game_loop", volume: 0.16)
        resultPlayer = makeBGMPlayer(named: "result_loop", volume: 0.20)

        successPlayer = makePlayer(named: "success")
        successPlayer?.volume = 0.45

        missPlayer = makePlayer(named: "miss")
        missPlayer?.volume = 0.38
    }

    func configure(bgmEnabled: Bool, soundEffectsEnabled: Bool) {
        self.bgmEnabled = bgmEnabled
        self.soundEffectsEnabled = soundEffectsEnabled
        if bgmEnabled {
            playCurrentBGM()
        } else {
            stopAllBGM(reset: true)
        }
    }

    func setBGMScene(_ scene: BGMScene) {
        guard currentScene != scene else {
            if bgmEnabled {
                playCurrentBGM()
            }
            return
        }
        stopAllBGM(reset: true)
        currentScene = scene
        if bgmEnabled {
            playCurrentBGM()
        }
    }

    func playSuccess() {
        play(successPlayer)
    }

    func playMiss() {
        play(missPlayer)
    }

    private func play(_ player: AVAudioPlayer?) {
        guard soundEffectsEnabled, let player else { return }
        player.currentTime = 0
        player.play()
    }

    private func playCurrentBGM() {
        let player = bgmPlayer(for: currentScene)
        guard let player, !player.isPlaying else { return }
        player.play()
    }

    private func stopAllBGM(reset: Bool) {
        for player in [menuPlayer, gamePlayer, resultPlayer] {
            player?.pause()
            if reset {
                player?.currentTime = 0
            }
        }
    }

    private func bgmPlayer(for scene: BGMScene) -> AVAudioPlayer? {
        switch scene {
        case .menu: return menuPlayer
        case .game: return gamePlayer
        case .result: return resultPlayer
        }
    }

    private func makeBGMPlayer(named name: String, volume: Float) -> AVAudioPlayer? {
        let player = makePlayer(named: name)
        player?.numberOfLoops = -1
        player?.volume = volume
        return player
    }

    private func makePlayer(named name: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav", subdirectory: "Audio") else {
            return nil
        }
        let player = try? AVAudioPlayer(contentsOf: url)
        player?.prepareToPlay()
        return player
    }
}
