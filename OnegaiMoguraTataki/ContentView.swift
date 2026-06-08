import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var appModel: AppModel
    @State private var route: AppRoute
    @State private var lastMode: GameMode
    @State private var lastStage: Stage

    init() {
        let state = Self.initialState()
        _route = State(initialValue: state.route)
        _lastMode = State(initialValue: state.mode)
        _lastStage = State(initialValue: state.stage)
    }

    var body: some View {
        Group {
            switch route {
            case .title:
                TitleScreen(
                    onStart: {
                        route = appModel.tutorialCompleted ? .modeSelect : .tutorial
                    },
                    onTutorial: { route = .tutorial },
                    onSettings: { route = .settings },
                    onParent: { route = .parentGate }
                )
            case .tutorial:
                TutorialScreen(onDone: {
                    appModel.tutorialCompleted = true
                    route = .modeSelect
                }, onBack: {
                    route = .title
                })
            case .modeSelect:
                ModeSelectScreen(
                    onBack: { route = .title },
                    onSelect: { mode in
                        if mode.isPremium && !appModel.isFullUnlocked {
                            route = .parentGate
                        } else {
                            lastMode = mode
                            route = .stageSelect(mode)
                        }
                    }
                )
            case .stageSelect(let mode):
                StageSelectScreen(
                    mode: mode,
                    onBack: { route = .modeSelect },
                    onLocked: { route = .parentGate },
                    onPlay: { stage in
                        lastMode = mode
                        lastStage = stage
                        route = .game(stage)
                    }
                )
            case .game(let stage):
                GameScreen(
                    stage: stage,
                    appModel: appModel,
                    onStageSelect: { route = .stageSelect(stage.mode) },
                    onHome: { route = .title },
                    onFinish: { result in route = .result(result) }
                )
            case .result(let result):
                ResultScreen(
                    result: result,
                    onReplay: { route = .game(result.stage) },
                    onNext: {
                        let stages = Stage.stages(for: result.stage.mode)
                        if let index = stages.firstIndex(of: result.stage), stages.indices.contains(index + 1) {
                            route = .game(stages[index + 1])
                        } else {
                            route = .stageSelect(result.stage.mode)
                        }
                    },
                    onStageSelect: { route = .stageSelect(result.stage.mode) }
                )
            case .settings:
                SettingsScreen(onBack: { route = .title }, onParent: { route = .parentGate })
            case .parentGate:
                ParentGateScreen(
                    onBack: { route = .title },
                    onPassed: { route = .parentInfo }
                )
            case .parentInfo:
                ParentInfoScreen(
                    onBack: { route = .title },
                    onUnlocked: { route = .stageSelect(lastMode) }
                )
            }
        }
        .animation(.easeInOut(duration: 0.18), value: route)
        .onAppear {
            AudioManager.shared.setBGMScene(Self.bgmScene(for: route))
        }
        .onChange(of: route) { _, newRoute in
            AudioManager.shared.setBGMScene(Self.bgmScene(for: newRoute))
        }
    }

    private static func bgmScene(for route: AppRoute) -> BGMScene {
        switch route {
        case .game:
            return .game
        case .result:
            return .result
        case .title, .tutorial, .modeSelect, .stageSelect, .settings, .parentGate, .parentInfo:
            return .menu
        }
    }

    private static func initialState() -> (route: AppRoute, mode: GameMode, stage: Stage) {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "--e2e-route"), args.indices.contains(index + 1) else {
            return (.title, .easy, Stage.catalog[0])
        }

        switch args[index + 1] {
        case "tutorial":
            return (.tutorial, .easy, Stage.catalog[0])
        case "mode":
            return (.modeSelect, .easy, Stage.catalog[0])
        case "stage":
            return (.stageSelect(.easy), .easy, Stage.catalog[0])
        case "game1":
            return (.game(Stage.catalog[0]), .easy, Stage.catalog[0])
        case "game3":
            return (.game(Stage.catalog[2]), .easy, Stage.catalog[2])
        case "settings":
            return (.settings, .easy, Stage.catalog[0])
        case "parentGate":
            return (.parentGate, .easy, Stage.catalog[0])
        case "parentInfo":
            return (.parentInfo, .easy, Stage.catalog[0])
        case "result":
            let stage = Stage.catalog[2]
            let result = GameResult(stage: stage, score: 260, bestScore: 260, previousBest: 180, misses: 1, maxCombo: 8)
            return (.result(result), .easy, stage)
        default:
            return (.title, .easy, Stage.catalog[0])
        }
    }
}

private struct TitleScreen: View {
    let onStart: () -> Void
    let onTutorial: () -> Void
    let onSettings: () -> Void
    let onParent: () -> Void

    var body: some View {
        ScreenScaffold {
            VStack(spacing: 22) {
                Spacer(minLength: 18)

                VStack(spacing: 6) {
                    Text("おねがい")
                        .font(.system(size: 46, weight: .black))
                        .foregroundStyle(Color(red: 1.0, green: 0.32, blue: 0.10))
                        .shadow(color: .white, radius: 1, y: 2)
                    Text("モグラたたき")
                        .font(.system(size: 42, weight: .black))
                        .foregroundStyle(Color(red: 0.27, green: 0.15, blue: 0.06))
                }
                .multilineTextAlignment(.center)

                ZStack(alignment: .bottom) {
                    Image.sprite("hole_open")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 210)
                    Image.sprite("mole_sign")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 170)
                        .offset(y: -38)
                    Text("よんで\nえらぼう！")
                        .font(.title3.weight(.black))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color(red: 0.28, green: 0.14, blue: 0.05))
                        .frame(width: 136, height: 70)
                        .offset(y: -68)
                }
                .frame(height: 240)

                VStack(spacing: 12) {
                    GameButton("スタート", systemImage: "play.fill", action: onStart)
                    HStack(spacing: 12) {
                        GameButton("あそびかた", systemImage: "book.fill", style: .secondary, action: onTutorial)
                        GameButton("設定", systemImage: "gearshape.fill", style: .quiet, action: onSettings)
                    }
                    GameButton("保護者の方へ", systemImage: "person.2.fill", style: .quiet, action: onParent)
                }
                .padding(.horizontal, 24)

                Spacer(minLength: 20)
            }
        }
    }
}

private struct TutorialScreen: View {
    let onDone: () -> Void
    let onBack: () -> Void

    var body: some View {
        ScreenScaffold {
            ScrollView {
                VStack(spacing: 16) {
                    HeaderBar(title: "あそびかた", onBack: onBack)

                    VStack(spacing: 12) {
                        TutorialCard(imageName: "mole_normal", title: "たたく", text: "にこにこモグラはタップ。すばやくできたらコンボがふえるよ。")
                        TutorialCard(imageName: "mole_sleeping", title: "まつ", text: "ねてるモグラはたたかない。さいごまで待てたらせいこう。")
                        TutorialCard(imageName: "mole_sign", title: "よむ", text: "看板のお願いを見て、たたくか、まつか、えらぼう。")
                        TutorialCard(imageName: "mole_help", title: "たすける", text: "こまっているモグラは長押し。やさしく助けると高得点。")
                    }

                    GameButton("わかった！", systemImage: "checkmark.circle.fill", action: onDone)
                }
                .padding(20)
            }
        }
    }
}

private struct TutorialCard: View {
    let imageName: String
    let title: String
    let text: String

    var body: some View {
        WoodenPanel {
            HStack(spacing: 14) {
                Image.sprite(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 84, height: 84)
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.title2.weight(.black))
                        .foregroundStyle(Color(red: 0.25, green: 0.14, blue: 0.06))
                    Text(text)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color(red: 0.35, green: 0.24, blue: 0.15))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
        }
    }
}

private struct ModeSelectScreen: View {
    @EnvironmentObject private var appModel: AppModel
    let onBack: () -> Void
    let onSelect: (GameMode) -> Void

    var body: some View {
        ScreenScaffold {
            VStack(spacing: 16) {
                HeaderBar(title: "モード", onBack: onBack)
                ForEach(GameMode.allCases) { mode in
                    Button {
                        onSelect(mode)
                    } label: {
                        WoodenPanel {
                            HStack(spacing: 14) {
                                Image(systemName: icon(for: mode))
                                    .font(.system(size: 36, weight: .black))
                                    .foregroundStyle(color(for: mode))
                                    .frame(width: 54)
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(mode.title)
                                            .font(.title2.weight(.black))
                                        if mode.isPremium && !appModel.isFullUnlocked {
                                            Label("ロック", systemImage: "lock.fill")
                                                .font(.caption.weight(.black))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(Color.gray.opacity(0.2))
                                                .clipShape(Capsule())
                                        }
                                    }
                                    Text(mode.subtitle)
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(.secondary)
                                    Text("\(mode.duration)秒")
                                        .font(.caption.weight(.black))
                                        .foregroundStyle(Color(red: 0.12, green: 0.43, blue: 0.62))
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.headline.weight(.black))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(20)
        }
    }

    private func icon(for mode: GameMode) -> String {
        switch mode {
        case .easy: "leaf.fill"
        case .normal: "book.fill"
        case .challenge: "crown.fill"
        }
    }

    private func color(for mode: GameMode) -> Color {
        switch mode {
        case .easy: Color(red: 0.21, green: 0.62, blue: 0.25)
        case .normal: Color(red: 0.08, green: 0.48, blue: 0.86)
        case .challenge: Color(red: 0.92, green: 0.46, blue: 0.10)
        }
    }
}

private struct StageSelectScreen: View {
    @EnvironmentObject private var appModel: AppModel
    let mode: GameMode
    let onBack: () -> Void
    let onLocked: () -> Void
    let onPlay: (Stage) -> Void

    var body: some View {
        ScreenScaffold {
            ScrollView {
                VStack(spacing: 14) {
                    HeaderBar(title: "\(mode.title)ステージ", onBack: onBack)
                    ForEach(Stage.stages(for: mode)) { stage in
                        StageRow(
                            stage: stage,
                            isPlayable: appModel.isPlayable(stage),
                            bestScore: appModel.bestScore(for: stage),
                            onTap: {
                                appModel.isPlayable(stage) ? onPlay(stage) : onLocked()
                            }
                        )
                    }
                    if mode == .easy {
                        WoodenPanel {
                            VStack(spacing: 10) {
                                Text("もっとあそぶ")
                                    .font(.title3.weight(.black))
                                Text("ふつう・むずかしい、速いおねがい、追加ステージは遊び放題パックで解放されます。")
                                    .font(.subheadline.weight(.semibold))
                                    .multilineTextAlignment(.center)
                                GameButton("保護者の方へ", systemImage: "lock.open.fill", style: .secondary, action: onLocked)
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
    }
}

private struct StageRow: View {
    let stage: Stage
    let isPlayable: Bool
    let bestScore: Int
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            WoodenPanel {
                HStack(spacing: 14) {
                    Text("\(stage.number)")
                        .font(.title.weight(.black))
                        .foregroundStyle(.white)
                        .frame(width: 50, height: 50)
                        .background(isPlayable ? Color(red: 0.96, green: 0.35, blue: 0.12) : .gray)
                        .clipShape(Circle())
                    VStack(alignment: .leading, spacing: 4) {
                        Text(stage.name)
                            .font(.headline.weight(.black))
                            .foregroundStyle(Color(red: 0.25, green: 0.14, blue: 0.06))
                        Text("\(stage.world) / \(stage.timeLimit)秒 / ベスト \(bestScore)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: isPlayable ? "play.fill" : "lock.fill")
                        .font(.title3.weight(.black))
                        .foregroundStyle(isPlayable ? Color(red: 0.20, green: 0.58, blue: 0.22) : .gray)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

private struct GameScreen: View {
    @StateObject private var viewModel: GameViewModel
    @State private var lastTick = Date()
    @State private var isStopMenuPresented: Bool

    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    let onStageSelect: () -> Void
    let onHome: () -> Void
    let onFinish: (GameResult) -> Void

    init(stage: Stage, appModel: AppModel, onStageSelect: @escaping () -> Void, onHome: @escaping () -> Void, onFinish: @escaping (GameResult) -> Void) {
        _viewModel = StateObject(wrappedValue: GameViewModel(stage: stage, appModel: appModel))
        _isStopMenuPresented = State(initialValue: ProcessInfo.processInfo.arguments.contains("--e2e-stop-menu"))
        self.onStageSelect = onStageSelect
        self.onHome = onHome
        self.onFinish = onFinish
    }

    var body: some View {
        ScreenScaffold {
            ZStack {
                VStack(spacing: 14) {
                    GameHUD(
                        score: viewModel.score,
                        remainingTime: Int(ceil(viewModel.remainingTime)),
                        combo: viewModel.combo,
                        onStop: { isStopMenuPresented = true }
                    )
                    .padding(.horizontal, 18)
                    .padding(.top, 12)

                    MissionStrip(text: viewModel.missionText)
                        .padding(.horizontal, 18)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 6) {
                        ForEach(0..<6, id: \.self) { index in
                            MoleHoleView(
                                mole: viewModel.moles[index],
                                feedback: viewModel.feedback?.holeIndex == index ? viewModel.feedback : nil,
                                onTap: { viewModel.tap(holeIndex: index) },
                                onHold: { viewModel.hold(holeIndex: index) }
                            )
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 26)
                    .frame(maxHeight: 365)

                    StageGoalStrip(stage: viewModel.stage)
                        .padding(.horizontal, 18)
                        .padding(.top, 8)

                    Spacer(minLength: 12)
                }
                .padding(.bottom, 8)

                if isStopMenuPresented {
                    StopMenuOverlay(
                        onResume: {
                            lastTick = Date()
                            isStopMenuPresented = false
                        },
                        onStageSelect: onStageSelect,
                        onHome: onHome
                    )
                }
            }
        }
        .onReceive(timer) { now in
            guard !isStopMenuPresented else {
                lastTick = now
                return
            }
            let delta = min(now.timeIntervalSince(lastTick), 0.25)
            lastTick = now
            viewModel.tick(delta: delta)
            if let result = viewModel.result {
                onFinish(result)
            }
        }
    }
}

private struct StageGoalStrip: View {
    let stage: Stage

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "flag.checkered")
                .font(.headline.weight(.black))
                .foregroundStyle(Color(red: 0.93, green: 0.45, blue: 0.10))
                .frame(width: 28)
            Text("ステージ \(stage.number)")
                .font(.subheadline.weight(.black))
            Spacer(minLength: 8)
            Text("めざせ \(stage.clearScore)")
                .font(.subheadline.weight(.black))
                .monospacedDigit()
        }
        .foregroundStyle(Color(red: 0.25, green: 0.14, blue: 0.06))
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(.white.opacity(0.82))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: .black.opacity(0.07), radius: 5, y: 3)
    }
}

private struct GameHUD: View {
    let score: Int
    let remainingTime: Int
    let combo: Int
    let onStop: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onStop) {
                Image(systemName: "stop.fill")
                    .font(.headline.weight(.black))
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(Color(red: 0.96, green: 0.52, blue: 0.10))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white.opacity(0.85), lineWidth: 2))
                    .shadow(color: .black.opacity(0.12), radius: 5, y: 3)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("ストップ")

            HStack(spacing: 0) {
                HUDMetric(systemImage: "star.fill", title: "スコア", value: "\(score)")
                Divider()
                    .frame(height: 38)
                    .padding(.horizontal, 2)
                HUDMetric(systemImage: "timer", title: "あと", value: "\(remainingTime)")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(.white.opacity(0.9))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 5, y: 3)

            if combo >= 2 {
                Text("\(combo)")
                    .font(.title3.weight(.black))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(Color(red: 0.93, green: 0.25, blue: 0.14))
                    .clipShape(Circle())
                    .overlay(alignment: .bottom) {
                        Text("COMBO")
                            .font(.system(size: 7, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .offset(y: 10)
                    }
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}

private struct StopMenuOverlay: View {
    let onResume: () -> Void
    let onStageSelect: () -> Void
    let onHome: () -> Void

    var body: some View {
        Color.black.opacity(0.26)
            .ignoresSafeArea()
            .overlay {
                WoodenPanel {
                    VStack(spacing: 12) {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 34, weight: .black))
                            .foregroundStyle(Color(red: 0.96, green: 0.52, blue: 0.10))
                        Text("ストップ")
                            .font(.largeTitle.weight(.black))
                            .foregroundStyle(Color(red: 0.25, green: 0.14, blue: 0.06))
                        GameButton("つづける", systemImage: "play.fill", action: onResume)
                        GameButton("ステージをえらぶ", systemImage: "list.bullet", style: .secondary, action: onStageSelect)
                        GameButton("ホームへ", systemImage: "house.fill", style: .quiet, action: onHome)
                    }
                    .frame(maxWidth: 300)
                }
                .padding(.horizontal, 24)
            }
    }
}

private struct HUDMetric: View {
    let systemImage: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: systemImage)
                .font(.title3.weight(.black))
                .foregroundStyle(Color(red: 0.0, green: 0.47, blue: 0.74))
                .frame(width: 24)
            VStack(alignment: .leading, spacing: -2) {
                Text(title)
                    .font(.caption2.weight(.black))
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.title2.weight(.black))
                    .monospacedDigit()
                    .foregroundStyle(Color(red: 0.25, green: 0.14, blue: 0.06))
            }
            .frame(minWidth: 58, alignment: .leading)
        }
        .padding(.horizontal, 6)
    }
}

private struct MissionStrip: View {
    let text: String

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: "lightbulb.fill")
                .font(.headline.weight(.black))
                .foregroundStyle(Color(red: 0.93, green: 0.55, blue: 0.07))
            Text(text)
                .font(.headline.weight(.black))
                .lineLimit(2)
                .minimumScaleFactor(0.72)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(Color(red: 0.25, green: 0.14, blue: 0.06))
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.white.opacity(0.88))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: .black.opacity(0.07), radius: 5, y: 3)
    }
}

private struct ResultScreen: View {
    let result: GameResult
    let onReplay: () -> Void
    let onNext: () -> Void
    let onStageSelect: () -> Void

    var body: some View {
        ScreenScaffold {
            ScrollView {
                VStack(spacing: 10) {
                    Text(result.rewardTitle)
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(Color(red: 1.0, green: 0.32, blue: 0.10))
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                        .padding(.top, 8)

                    ResultRewardBadge(result: result)
                    StarRating(count: result.stars)

                    Text(result.rewardMessage)
                        .font(.headline.weight(.black))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color(red: 0.27, green: 0.16, blue: 0.08))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(.white.opacity(0.82))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                    WoodenPanel {
                        VStack(spacing: 8) {
                            ResultLine(title: "スコア", value: "\(result.score)")
                            ResultLine(title: "ベスト", value: "\(result.bestScore)")
                            ResultLine(title: "コンボ", value: "\(result.maxCombo)")
                            ResultLine(title: "ミス", value: "\(result.misses)")
                        }
                    }

                    VStack(spacing: 10) {
                        GameButton("もういちど", systemImage: "arrow.clockwise", action: onReplay)
                        HStack(spacing: 10) {
                            GameButton("次へ", systemImage: "arrow.right", style: .secondary, action: onNext)
                            GameButton("ステージ選択", systemImage: "list.bullet", style: .quiet, action: onStageSelect)
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
    }
}

private struct ResultRewardBadge: View {
    let result: GameResult

    var body: some View {
        ZStack {
            Image.sprite("effect_star")
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
                .opacity(0.75)
                .offset(x: -78, y: -20)
                .rotationEffect(.degrees(-16))
            Image.sprite("effect_heart")
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .opacity(0.78)
                .offset(x: 78, y: -18)
                .rotationEffect(.degrees(14))

            VStack(spacing: 2) {
                Image.sprite("mole_happy")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 106)
                Text(result.stampText)
                    .font(.headline.weight(.black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.68)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Color(red: 0.95, green: 0.32, blue: 0.12))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(.white.opacity(0.9), lineWidth: 2))
                    .shadow(color: .black.opacity(0.13), radius: 5, y: 3)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 140)
    }
}

private struct ResultLine: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.headline.weight(.bold))
            Spacer()
            Text(value)
                .font(.title3.weight(.black))
                .monospacedDigit()
        }
        .foregroundStyle(Color(red: 0.27, green: 0.16, blue: 0.08))
    }
}

private struct SettingsScreen: View {
    @EnvironmentObject private var appModel: AppModel
    let onBack: () -> Void
    let onParent: () -> Void

    var body: some View {
        ScreenScaffold {
            VStack(spacing: 16) {
                HeaderBar(title: "設定", onBack: onBack)
                WoodenPanel {
                    VStack(spacing: 14) {
                        Toggle("BGM", isOn: $appModel.bgmEnabled)
                        Toggle("効果音", isOn: $appModel.soundEffectsEnabled)
                        Toggle("振動", isOn: $appModel.vibrationEnabled)
                    }
                    .font(.headline.weight(.bold))
                    .tint(Color(red: 0.17, green: 0.61, blue: 0.24))
                }
                WoodenPanel {
                    VStack(spacing: 10) {
                        Text(appModel.isFullUnlocked ? "遊び放題パック：解放済み" : "遊び放題パック：未解放")
                            .font(.headline.weight(.black))
                        GameButton("購入と復元", systemImage: "person.2.fill", style: .secondary, action: onParent)
                    }
                }
                Spacer()
            }
            .padding(20)
        }
    }
}

private struct ParentGateScreen: View {
    @State private var didHold = false
    @State private var answer = ""
    @State private var factorA = Int.random(in: 12...29)
    @State private var factorB = Int.random(in: 12...29)
    let onBack: () -> Void
    let onPassed: () -> Void

    private var correctAnswer: Int {
        factorA * factorB
    }

    private var canPass: Bool {
        didHold && Int(answer.trimmingCharacters(in: .whitespacesAndNewlines)) == correctAnswer
    }

    var body: some View {
        ScreenScaffold {
            VStack(spacing: 18) {
                HeaderBar(title: "保護者の方へ", onBack: onBack)
                WoodenPanel {
                    VStack(spacing: 16) {
                        Image(systemName: "person.2.badge.gearshape.fill")
                            .font(.system(size: 46, weight: .black))
                            .foregroundStyle(Color(red: 0.10, green: 0.45, blue: 0.78))
                        Text("保護者確認")
                            .font(.title.weight(.black))
                        Text("3秒長押ししてから、\(factorA) × \(factorB) の答えを入力してください。")
                            .font(.body.weight(.semibold))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                        Text("\(factorA) × \(factorB)")
                            .font(.largeTitle.weight(.black))
                            .monospacedDigit()
                            .foregroundStyle(Color(red: 0.25, green: 0.14, blue: 0.06))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(.white.opacity(0.86))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        Text(didHold ? "長押しできました" : "ここを3秒長押し")
                            .font(.headline.weight(.black))
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(didHold ? Color.green.opacity(0.28) : Color.orange.opacity(0.25))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .onLongPressGesture(minimumDuration: 3) {
                                didHold = true
                            }
                        TextField("答え", text: $answer)
                            .keyboardType(.numberPad)
                            .font(.title2.weight(.black))
                            .multilineTextAlignment(.center)
                            .padding()
                            .background(.white.opacity(0.92))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        GameButton("進む", systemImage: "checkmark.circle.fill", action: onPassed)
                            .disabled(!canPass)
                            .opacity(canPass ? 1 : 0.45)
                    }
                }
                Spacer()
            }
            .padding(20)
        }
    }
}

private struct ParentInfoScreen: View {
    @EnvironmentObject private var appModel: AppModel
    let onBack: () -> Void
    let onUnlocked: () -> Void

    var body: some View {
        ScreenScaffold {
            ScrollView {
                VStack(spacing: 16) {
                    HeaderBar(title: "遊び放題パック", onBack: onBack)
                    WoodenPanel {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("\(appModel.purchaseDisplayPrice)の買い切りで、すべてのステージとモードが遊べるようになります。")
                                .font(.headline.weight(.black))
                            ParentPoint(systemImage: "nosign", text: "広告なし")
                            ParentPoint(systemImage: "lock.open.fill", text: "全ステージ・ふつう・むずかしい解放")
                            ParentPoint(systemImage: "bolt.fill", text: "速いおねがいと追加ステージを解放")
                            ParentPoint(systemImage: "arrow.clockwise.circle.fill", text: "購入後は復元できます")
                        }
                    }
                    WoodenPanel {
                        VStack(spacing: 12) {
                            if appModel.isFullUnlocked {
                                Text("解放済みです")
                                    .font(.title3.weight(.black))
                            } else {
                                if let purchaseMessage {
                                    Text(purchaseMessage)
                                        .font(.subheadline.weight(.bold))
                                        .multilineTextAlignment(.center)
                                        .foregroundStyle(.secondary)
                                }
                                GameButton(purchaseButtonTitle, systemImage: "cart.fill") {
                                    Task {
                                        await appModel.purchaseFullGame()
                                        if appModel.isFullUnlocked {
                                            onUnlocked()
                                        }
                                    }
                                }
                                .disabled(!canPurchase)
                                .opacity(canPurchase ? 1 : 0.48)
                            }
                            GameButton("購入を復元する", systemImage: "arrow.clockwise", style: .secondary) {
                                Task {
                                    await appModel.restorePurchases()
                                    if appModel.isFullUnlocked {
                                        onUnlocked()
                                    }
                                }
                            }
                            .disabled(isBusy)
                            .opacity(isBusy ? 0.48 : 1)
                        }
                    }
                }
                .padding(20)
            }
        }
        .task {
            await appModel.refreshPurchases()
        }
    }

    private var isBusy: Bool {
        switch appModel.purchaseState {
        case .loading, .purchasing, .restoring:
            return true
        case .idle, .purchased, .unavailable, .failed:
            return false
        }
    }

    private var canPurchase: Bool {
        guard !isBusy, !appModel.isFullUnlocked else { return false }
        if case .unavailable = appModel.purchaseState {
            return false
        }
        return true
    }

    private var purchaseButtonTitle: String {
        switch appModel.purchaseState {
        case .loading:
            return "読み込み中"
        case .purchasing:
            return "購入中"
        default:
            return "\(appModel.purchaseDisplayPrice)で遊び放題にする"
        }
    }

    private var purchaseMessage: String? {
        if case .restoring = appModel.purchaseState {
            return "購入を復元しています。"
        }
        return appModel.purchaseState.message
    }
}

private struct ParentPoint: View {
    let systemImage: String
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.headline.weight(.black))
                .foregroundStyle(Color(red: 0.11, green: 0.48, blue: 0.74))
                .frame(width: 28)
            Text(text)
                .font(.body.weight(.semibold))
        }
    }
}

private struct HeaderBar: View {
    let title: String
    let onBack: () -> Void

    var body: some View {
        HStack {
            RoundIconButton(systemImage: "chevron.left", color: Color(red: 0.14, green: 0.49, blue: 0.75), action: onBack)
            Text(title)
                .font(.title.weight(.black))
                .foregroundStyle(Color(red: 0.25, green: 0.14, blue: 0.06))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer()
        }
    }
}
