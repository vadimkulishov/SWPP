import SwiftUI
import UIKit

struct SplashScreen: View {

    let onFinished: () -> Void

    // MARK: - Colors

    private let orange = Color(
        red: 0.98,
        green: 0.38,
        blue: 0.10
    )

    private let amber = Color(
        red: 1.0,
        green: 0.56,
        blue: 0.14
    )

    private let coral = Color(
        red: 0.93,
        green: 0.24,
        blue: 0.15
    )

    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("swpp.appearance") private var appearance = SWPPAppearance.system.rawValue

    private var selectedAppearance: SWPPAppearance {
        SWPPAppearance(rawValue: appearance) ?? .system
    }

    private var isDarkMode: Bool {
        switch selectedAppearance {
        case .light:
            return false
        case .dark:
            return true
        case .system:
            return colorScheme == .dark
        }
    }

    private var ink: Color {
        isDarkMode
            ? Color(red: 0.94, green: 0.93, blue: 0.91)
            : Color(red: 0.11, green: 0.11, blue: 0.12)
    }

    // MARK: - Code Block Layout

    private struct CodeBlockRow {
        let widths: [CGFloat]
    }

    // Each row contains code-like fragments across the full canvas width.
    // The Swift symbol mask defines the bird silhouette, including its beak.
    private let codeRows: [CodeBlockRow] = [
        .init(widths: [0.42, 0.24, 0.34]),
        .init(widths: [0.25, 0.32, 0.23, 0.20]),
        .init(widths: [0.20, 0.24, 0.28, 0.28]),
        .init(widths: [0.26, 0.18, 0.31, 0.25]),
        .init(widths: [0.19, 0.22, 0.20, 0.23, 0.16]),
        .init(widths: [0.24, 0.17, 0.25, 0.19, 0.15]),
        .init(widths: [0.18, 0.22, 0.19, 0.23, 0.18]),
        .init(widths: [0.25, 0.17, 0.20, 0.22, 0.16]),
        .init(widths: [0.20, 0.18, 0.24, 0.19, 0.19]),
        .init(widths: [0.23, 0.19, 0.18, 0.22, 0.18]),
        .init(widths: [0.18, 0.22, 0.19, 0.23, 0.18]),
        .init(widths: [0.24, 0.18, 0.25, 0.18, 0.15]),
        .init(widths: [0.20, 0.25, 0.22, 0.19, 0.14]),
        .init(widths: [0.27, 0.21, 0.29, 0.23]),
        .init(widths: [0.29, 0.34, 0.37]),
        .init(widths: [0.39, 0.31, 0.30])
    ]

    private var totalBlockCount: Int {
        codeRows.reduce(0) { $0 + $1.widths.count }
    }

    // MARK: - Animation State

    @State private var revealedBlocks = 0
    @State private var titleVisible = false
    @State private var ambientPulse = false
    @State private var shimmerOffset: CGFloat = -1.25
    @State private var logoSettled = false
    @State private var solidLogoProgress: CGFloat = 0

    // MARK: - Body

    var body: some View {
        ZStack {
            background

            VStack(alignment: .center, spacing: 24) {
                ZStack(alignment: .center) {
                    // Soft orange light behind the mark.
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    orange.opacity(
                                        ambientPulse
                                            ? (isDarkMode ? 0.27 : 0.20)
                                            : (isDarkMode ? 0.17 : 0.12)
                                    ),
                                    amber.opacity(isDarkMode ? 0.085 : 0.055),
                                    .clear
                                ],
                                center: .center,
                                startRadius: 8,
                                endRadius: 155
                            )
                        )
                        .frame(width: 310, height: 310)
                        .blur(radius: 25)
                        .scaleEffect(ambientPulse ? 1.09 : 0.94)

                    // The logo remains a mosaic of code blocks from start to finish.
                    // First, the Swift silhouette is assembled from individual code blocks.
                    codeMosaic
                        .opacity(1 - solidLogoProgress)
                        .scaleEffect(logoSettled ? 1.0 : 0.97)
                        .rotationEffect(.degrees(logoSettled ? 0 : -1.2))
                        .shadow(
                            color: orange.opacity(
                                isDarkMode
                                    ? (logoSettled ? 0.38 : 0.22)
                                    : (logoSettled ? 0.24 : 0.12)
                            ),
                            radius: logoSettled ? 22 : 12,
                            y: 7
                        )

                    // Once the mosaic is complete, it fills into a solid Swift gradient mark.
                    solidSwiftLogo
                        .opacity(solidLogoProgress)
                        .scaleEffect(logoSettled ? 1.0 : 0.97)
                        .shadow(
                            color: orange.opacity(
                                (isDarkMode ? 0.38 : 0.25) * solidLogoProgress
                            ),
                            radius: 22,
                            y: 7
                        )

                    // A finishing highlight travels across the fully filled logo.
                    logoShimmer
                        .opacity(solidLogoProgress)
                }
                .frame(width: 280, height: 220, alignment: .center)

                Text("SWPP")
                    .font(.system(size: 43, weight: .bold, design: .default))
                    .tracking(4)
                    .foregroundStyle(ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: true, vertical: false)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .opacity(titleVisible ? 1 : 0)
                    .offset(y: titleVisible ? 0 : 11)
                    .scaleEffect(titleVisible ? 1 : 0.96)
                    .animation(
                        .spring(response: 0.62, dampingFraction: 0.78),
                        value: titleVisible
                    )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        // Center the composition against the full display, not only the safe area.
        .ignoresSafeArea()
        .preferredColorScheme(selectedAppearance.colorScheme)
        .animation(.easeInOut(duration: 0.32), value: isDarkMode)
        .task {
            await runSequence()
        }
    }

    // MARK: - Background

    private var background: some View {
        ZStack {
            LinearGradient(
                colors: isDarkMode
                    ? [
                        Color(red: 0.035, green: 0.038, blue: 0.045),
                        Color(red: 0.075, green: 0.070, blue: 0.075),
                        Color(red: 0.025, green: 0.027, blue: 0.033)
                    ]
                    : [
                        .white,
                        Color(red: 1.0, green: 0.99, blue: 0.975),
                        .white
                    ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            orange.opacity(isDarkMode ? 0.19 : 0.075),
                            amber.opacity(isDarkMode ? 0.075 : 0.035),
                            .clear
                        ],
                        center: .center,
                        startRadius: 10,
                        endRadius: 270
                    )
                )
                .frame(width: 540, height: 540)
                .blur(radius: isDarkMode ? 42 : 34)
                .offset(y: -65)

            if isDarkMode {
                // A subtle vignette keeps the dark splash cinematic without
                // competing with the bright orange code mosaic.
                RadialGradient(
                    colors: [
                        .clear,
                        Color.black.opacity(0.22)
                    ],
                    center: .center,
                    startRadius: 120,
                    endRadius: 520
                )
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // MARK: - Code Mosaic

    private var codeMosaic: some View {
        GeometryReader { geometry in
            VStack(spacing: 3) {
                ForEach(codeRows.indices, id: \.self) { rowIndex in
                    let row = codeRows[rowIndex]
                    let gap: CGFloat = 3
                    let blockCount = row.widths.count
                    let totalWeight = row.widths.reduce(0, +)
                    let blockStartIndex = codeRows
                        .prefix(rowIndex)
                        .reduce(0) { $0 + $1.widths.count }

                    // Every row spans the complete mask width. The Swift symbol
                    // clips away everything outside the bird, while full-width
                    // rows guarantee that narrow areas such as the beak are not
                    // accidentally left transparent by hand-tuned side insets.
                    let availableWidth = max(
                        0,
                        geometry.size.width - gap * CGFloat(blockCount - 1)
                    )

                    HStack(spacing: gap) {
                        ForEach(row.widths.indices, id: \.self) { blockIndex in
                            let globalIndex = blockStartIndex + blockIndex
                            let isVisible = globalIndex < revealedBlocks

                            codeSnippetBlock(
                                row: rowIndex,
                                block: blockIndex
                            )
                            .frame(
                                width: availableWidth * row.widths[blockIndex]
                                    / max(totalWeight, 0.001),
                                height: 9
                            )
                            .opacity(isVisible ? 1 : 0)
                            .scaleEffect(isVisible ? 1 : 0.55)
                            .offset(
                                x: isVisible ? 0 : (globalIndex.isMultiple(of: 2) ? -9 : 9),
                                y: isVisible ? 0 : 5
                            )
                            .animation(
                                .spring(response: 0.34, dampingFraction: 0.72),
                                value: revealedBlocks
                            )
                        }
                    }
                    .frame(height: 9)
                }
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .center
            )
        }
        // The exact Swift symbol silhouette clips every individual code fragment.
        .mask {
            Image(systemName: "swift")
                .resizable()
                .scaledToFit()
        }
        .frame(width: 260, height: 195)
    }

    // MARK: - Individual Code Fragments

    private func codeSnippetBlock(row: Int, block: Int) -> some View {
        let variant = (row + block) % 4
        let colors: [Color] = {
            switch variant {
            case 0:
                return [amber, orange]
            case 1:
                return [orange, coral]
            case 2:
                return [Color(red: 1.0, green: 0.48, blue: 0.18), amber]
            default:
                return [coral, orange]
            }
        }()

        return RoundedRectangle(cornerRadius: 2.5, style: .continuous)
            .fill(
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                GeometryReader { geometry in
                    HStack(spacing: 2) {
                        Capsule()
                            .fill(.white.opacity(0.72))
                            .frame(
                                width: max(2, geometry.size.width * 0.25),
                                height: 1.3
                            )

                        Capsule()
                            .fill(.white.opacity(0.38))
                            .frame(
                                width: max(2, geometry.size.width * 0.13),
                                height: 1.3
                            )
                    }
                    .padding(.horizontal, 3)
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity
                    )
                }
                .clipped()
            }
            .overlay {
                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .stroke(.white.opacity(0.14), lineWidth: 0.5)
            }
            .shadow(
                color: orange.opacity(isDarkMode ? 0.28 : 0.15),
                radius: isDarkMode ? 3 : 2,
                y: 1
            )
    }

    // MARK: - Fully Filled Swift Logo

    private var solidSwiftLogo: some View {
        Image(systemName: "swift")
            .resizable()
            .scaledToFit()
            .frame(width: 260, height: 195)
            .foregroundStyle(
                LinearGradient(
                    colors: [amber, orange, coral],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
    }

    // MARK: - Shimmer Across the Completed Logo

    private var logoShimmer: some View {
        let logoMask = Image(systemName: "swift")
            .resizable()
            .scaledToFit()
            .frame(width: 260, height: 195)

        return LinearGradient(
            colors: [
                .clear,
                .white.opacity(0.96),
                .clear
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
        .frame(width: 58, height: 210)
        .rotationEffect(.degrees(-24))
        .offset(x: shimmerOffset * 270)
        .mask {
            logoMask
        }
        .shadow(
            color: orange.opacity(isDarkMode ? 0.34 : 0.22),
            radius: 12
        )
    }

    // MARK: - Animation Sequence

    @MainActor
    private func runSequence() async {
        let softHaptic = UIImpactFeedbackGenerator(style: .rigid)
        let heavyHaptic = UIImpactFeedbackGenerator(style: .heavy)
        let successHaptic = UINotificationFeedbackGenerator()

        softHaptic.prepare()
        heavyHaptic.prepare()
        successHaptic.prepare()

        withAnimation(
            .easeInOut(duration: 1.8)
                .repeatForever(autoreverses: true)
        ) {
            ambientPulse = true
        }

        guard await pause(180) else { return }

        // Assemble every fragment individually, left/right in alternating order.
        var processedBlocks = 0

        for row in codeRows {
            guard !Task.isCancelled else { return }

            for _ in row.widths {
                processedBlocks += 1

                withAnimation(
                    .spring(response: 0.34, dampingFraction: 0.72)
                ) {
                    revealedBlocks = processedBlocks
                }

                guard await pause(19) else { return }
            }

            // Strong tactile accents as each line of the mark locks into place.
            softHaptic.impactOccurred(intensity: 0.82)
            softHaptic.prepare()

            guard await pause(28) else { return }
        }

        guard await pause(160) else { return }

        // The complete Swift silhouette is now formed entirely from code blocks.
        withAnimation(
            .spring(response: 0.72, dampingFraction: 0.68)
        ) {
            logoSettled = true
        }

        guard await pause(180) else { return }

        // The assembled code mosaic smoothly fills into one continuous orange gradient.
        withAnimation(.easeInOut(duration: 0.65)) {
            solidLogoProgress = 1
        }

        // Three maximum-strength UIKit impacts mark the completed logo.
        // iOS controls the final vibration amplitude on the physical device.
        for pulse in 0..<3 {
            guard !Task.isCancelled else { return }
            heavyHaptic.impactOccurred(intensity: 1.0)
            heavyHaptic.prepare()

            if pulse < 2 {
                guard await pause(105) else { return }
            }
        }

        successHaptic.notificationOccurred(.success)

        guard await pause(250) else { return }

        // App name appears beneath the completed code mosaic.
        withAnimation(
            .spring(response: 0.62, dampingFraction: 0.78)
        ) {
            titleVisible = true
        }

        guard await pause(180) else { return }

        // One final light sweep across the code-built Swift logo.
        withAnimation(.easeInOut(duration: 1.2)) {
            shimmerOffset = 1.25
        }

        guard await pause(1450) else { return }
        onFinished()
    }

    // MARK: - Safe Delay

    @MainActor
    private func pause(_ milliseconds: Int) async -> Bool {
        do {
            try await Task.sleep(
                for: .milliseconds(Int64(milliseconds))
            )
            return !Task.isCancelled
        } catch {
            return false
        }
    }
}
