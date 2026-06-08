import SwiftUI
import UIKit

enum SpriteLoader {
    static func image(named name: String) -> UIImage {
        if let url = Bundle.main.url(forResource: name, withExtension: "png", subdirectory: "Sprites"),
           let image = UIImage(contentsOfFile: url.path) {
            return image
        }
        return UIImage()
    }
}

extension Image {
    static func sprite(_ name: String) -> Image {
        Image(uiImage: SpriteLoader.image(named: name))
    }
}

struct GrassBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.54, green: 0.84, blue: 0.96), Color(red: 0.91, green: 0.97, blue: 0.65)],
                startPoint: .top,
                endPoint: .bottom
            )
            VStack {
                Spacer()
                HStack(alignment: .bottom, spacing: 0) {
                    Hill(color: Color(red: 0.48, green: 0.78, blue: 0.32), height: 150)
                    Hill(color: Color(red: 0.41, green: 0.72, blue: 0.28), height: 185)
                    Hill(color: Color(red: 0.58, green: 0.84, blue: 0.36), height: 135)
                }
                .frame(height: 210)
            }
            VStack {
                Spacer()
                Rectangle()
                    .fill(Color(red: 0.62, green: 0.82, blue: 0.30))
                    .frame(height: 310)
            }
        }
        .ignoresSafeArea()
    }
}

private struct Hill: View {
    let color: Color
    let height: CGFloat

    var body: some View {
        UnevenRoundedRectangle(topLeadingRadius: 120, topTrailingRadius: 120)
            .fill(color)
            .frame(maxWidth: .infinity)
            .frame(height: height)
    }
}

struct ScreenScaffold<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ZStack {
            GrassBackground()
            content
        }
        .fontDesign(.rounded)
    }
}

struct GameButton: View {
    enum Style {
        case primary
        case secondary
        case danger
        case quiet
    }

    let title: String
    let systemImage: String?
    let style: Style
    let action: () -> Void

    init(_ title: String, systemImage: String? = nil, style: Style = .primary, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.style = style
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Label {
                Text(title)
                    .font(.headline)
                    .lineLimit(2)
                    .minimumScaleFactor(0.76)
            } icon: {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.title3.weight(.black))
                }
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding(.horizontal, 16)
            .foregroundStyle(foreground)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(.white.opacity(0.75), lineWidth: 2)
            }
            .shadow(color: .black.opacity(0.14), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    private var background: LinearGradient {
        switch style {
        case .primary:
            LinearGradient(colors: [Color(red: 1.0, green: 0.56, blue: 0.16), Color(red: 0.96, green: 0.30, blue: 0.12)], startPoint: .top, endPoint: .bottom)
        case .secondary:
            LinearGradient(colors: [Color(red: 0.24, green: 0.69, blue: 0.95), Color(red: 0.08, green: 0.45, blue: 0.82)], startPoint: .top, endPoint: .bottom)
        case .danger:
            LinearGradient(colors: [Color(red: 0.98, green: 0.37, blue: 0.46), Color(red: 0.86, green: 0.18, blue: 0.28)], startPoint: .top, endPoint: .bottom)
        case .quiet:
            LinearGradient(colors: [Color.white.opacity(0.92), Color(red: 0.98, green: 0.92, blue: 0.76)], startPoint: .top, endPoint: .bottom)
        }
    }

    private var foreground: Color {
        style == .quiet ? Color(red: 0.23, green: 0.15, blue: 0.08) : .white
    }
}

struct RoundIconButton: View {
    let systemImage: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.title2.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(color)
                .clipShape(Circle())
                .overlay(Circle().stroke(.white.opacity(0.8), lineWidth: 2))
                .shadow(color: .black.opacity(0.15), radius: 7, y: 4)
        }
        .buttonStyle(.plain)
    }
}

struct WoodenPanel<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(Color(red: 1.0, green: 0.91, blue: 0.69))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color(red: 0.46, green: 0.26, blue: 0.11), lineWidth: 4)
            }
            .shadow(color: .black.opacity(0.12), radius: 10, y: 5)
    }
}

struct StatPill: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.headline.weight(.black))
                .foregroundStyle(Color(red: 0.0, green: 0.46, blue: 0.75))
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.title3.weight(.black))
                    .foregroundStyle(Color(red: 0.27, green: 0.16, blue: 0.08))
                    .monospacedDigit()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct MoleHoleView: View {
    let mole: ActiveMole?
    let feedback: GameFeedback?
    let onTap: () -> Void
    let onHold: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            ZStack(alignment: .bottom) {
                Image.sprite("hole_open")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .shadow(color: .black.opacity(0.18), radius: 5, y: 4)

                if let mole {
                    VStack(spacing: -6) {
                        if mole.kind == .signTap || mole.kind == .signDontTap || mole.kind == .signWait {
                            SignLabel(text: mole.kind.instruction)
                                .frame(maxWidth: 128)
                        }
                        Image.sprite(mole.kind.assetName)
                            .resizable()
                            .scaledToFit()
                            .frame(height: mole.kind == .help ? 110 : 104)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    .offset(y: mole.kind == .sleeping ? -14 : -24)
                }
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
            .scaleEffect(feedback == nil ? 1.0 : 1.05)

            if let feedback {
                HStack(spacing: 5) {
                    Image(systemName: feedback.isPositive ? "sparkles" : "exclamationmark.triangle.fill")
                        .font(.system(size: 16, weight: .black))
                    Text(feedback.text)
                        .font(.system(size: 23, weight: .black, design: .rounded))
                        .monospacedDigit()
                }
                .foregroundStyle(feedback.isPositive ? Color(red: 0.08, green: 0.56, blue: 0.20) : Color(red: 0.86, green: 0.16, blue: 0.20))
                .padding(.horizontal, 11)
                .padding(.vertical, 5)
                .background(.white.opacity(0.9))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(feedback.isPositive ? Color(red: 0.50, green: 0.80, blue: 0.24).opacity(0.55) : Color(red: 0.95, green: 0.35, blue: 0.20).opacity(0.5), lineWidth: 2)
                }
                .shadow(color: .black.opacity(0.13), radius: 5, y: 3)
                .offset(y: -2)
                .rotationEffect(.degrees(feedback.isPositive ? -3 : 3))
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(height: 158)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .onLongPressGesture(minimumDuration: 0.55, perform: onHold)
        .animation(.spring(response: 0.24, dampingFraction: 0.68), value: mole?.id)
        .animation(.spring(response: 0.22, dampingFraction: 0.55), value: feedback?.id)
    }
}

struct SignLabel: View {
    let text: String

    var body: some View {
        Text(text.replacingOccurrences(of: "！", with: "!\n"))
            .font(.caption.weight(.black))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.62)
            .foregroundStyle(Color(red: 0.28, green: 0.14, blue: 0.05))
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .frame(minHeight: 36)
            .background(Color(red: 1.0, green: 0.91, blue: 0.68))
            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .stroke(Color(red: 0.48, green: 0.27, blue: 0.12), lineWidth: 2)
            }
    }
}

struct StarRating: View {
    let count: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: index < count ? "star.fill" : "star")
                    .font(.system(size: 36, weight: .black))
                    .foregroundStyle(index < count ? Color(red: 1.0, green: 0.76, blue: 0.08) : .white.opacity(0.7))
                    .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
            }
        }
        .accessibilityLabel("星 \(count)")
    }
}
