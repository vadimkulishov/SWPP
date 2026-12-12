import SwiftUI

// MARK: - App Appearance

enum SWPPAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "Системная"
        case .light: return "Светлая"
        case .dark: return "Тёмная"
        }
    }

    var description: String {
        switch self {
        case .system: return "Как на устройстве"
        case .light: return "Светлое оформление"
        case .dark: return "Тёмное оформление"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

// MARK: - Settings Screen

struct SettingsScreen: View {
    @AppStorage("swpp.appearance") private var appearance = SWPPAppearance.system.rawValue
    @AppStorage("swpp.hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("swpp.dailyGoalMinutes") private var dailyGoalMinutes = 20

    private var selectedAppearance: SWPPAppearance {
        SWPPAppearance(rawValue: appearance) ?? .system
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    profileHeader

                    settingsGroup(title: "ОСНОВНОЕ") {
                        SettingsNavigationRow(
                            icon: "paintpalette.fill",
                            iconColor: SWPPStyle.orange,
                            title: "Оформление",
                            subtitle: "Тема и внешний вид",
                            value: selectedAppearance.title,
                            destination: AppearanceSettingsView()
                        )

                        SettingsDivider()

                        SettingsNavigationRow(
                            icon: "target",
                            iconColor: .green,
                            title: "Цель обучения",
                            subtitle: "Ежедневное время занятий",
                            value: "\(dailyGoalMinutes) мин",
                            destination: LearningPreferencesView()
                        )
                    }

                    settingsGroup(title: "ОТКЛИКИ") {
                        SettingsToggleRow(
                            icon: "hand.tap.fill",
                            iconColor: .purple,
                            title: "Тактильные отклики",
                            subtitle: "Вибрация при действиях",
                            isOn: $hapticsEnabled
                        )
                    }

                    settingsGroup(title: "ПРИЛОЖЕНИЕ") {
                        SettingsNavigationRow(
                            icon: "info.circle.fill",
                            iconColor: .blue,
                            title: "О приложении",
                            subtitle: "Версия и информация о SWPP",
                            destination: AboutSWPPView()
                        )
                    }

                    Text("SWPP помогает изучать Swift и SwiftUI в удобном темпе.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .padding(.top, 1)
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 30)
            }
            .background(SWPPStyle.groupedBackground)
            .scrollIndicators(.hidden)
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.large)
        }
        .tint(SWPPStyle.orange)
    }

    // MARK: - Header

    private var profileHeader: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [SWPPStyle.amber, SWPPStyle.orange, SWPPStyle.coral],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 58, height: 58)

                Image(systemName: "swift")
                    .font(.system(size: 30, weight: .medium))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("SWPP")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(.primary)

                Text("Твоё пространство для Swift")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

        }
        .padding(16)
        .background(
            SWPPStyle.cardBackground,
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(.quaternary, lineWidth: 1)
        }
    }

    // MARK: - Group Builder

    private func settingsGroup<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(title)
                .font(.caption.weight(.bold))
                .tracking(1.15)
                .foregroundStyle(.secondary)
                .padding(.leading, 4)

            VStack(spacing: 0) {
                content()
            }
            .background(
                SWPPStyle.cardBackground,
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(.quaternary, lineWidth: 1)
            }
        }
    }
}

// MARK: - Shared Style

private enum SWPPStyle {
    static let orange = Color(red: 0.96, green: 0.39, blue: 0.13)
    static let amber = Color(red: 1.0, green: 0.58, blue: 0.18)
    static let coral = Color(red: 0.91, green: 0.25, blue: 0.17)

    static let groupedBackground = Color(.systemGroupedBackground)
    static let cardBackground = Color(.secondarySystemGroupedBackground)
}

// MARK: - Settings Navigation Row

private struct SettingsNavigationRow<Destination: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    var value: String? = nil
    let destination: Destination

    var body: some View {
        NavigationLink {
            destination
        } label: {
            HStack(spacing: 12) {
                SettingsIcon(icon: icon, color: iconColor)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.primary)

                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                if let value {
                    Text(value)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Settings Toggle Row

private struct SettingsToggleRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            SettingsIcon(icon: icon, color: iconColor)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.primary)

                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .tint(SWPPStyle.orange)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
    }
}

// MARK: - Settings Icon

private struct SettingsIcon: View {
    let icon: String
    let color: Color

    var body: some View {
        Image(systemName: icon)
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 36, height: 36)
            .background(
                LinearGradient(
                    colors: [color.opacity(0.88), color],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 11, style: .continuous)
            )
    }
}

// MARK: - Group Divider

private struct SettingsDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.07))
            .frame(height: 1)
            .padding(.leading, 62)
    }
}

// MARK: - Appearance Settings

private struct AppearanceSettingsView: View {
    @AppStorage("swpp.appearance") private var appearance = SWPPAppearance.system.rawValue

    var body: some View {
        Form {
            Section {
                Picker("Оформление", selection: $appearance) {
                    ForEach(SWPPAppearance.allCases) { option in
                        Text(option.title).tag(option.rawValue)
                    }
                }
                .pickerStyle(.inline)
            } header: {
                Text("ТЕМА ПРИЛОЖЕНИЯ")
            } footer: {
                Text("Системная тема автоматически меняется вместе с настройками оформления iPhone.")
            }

            Section {
                HStack(spacing: 12) {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [SWPPStyle.amber, SWPPStyle.orange, SWPPStyle.coral],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 28, height: 28)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Оранжевый SWPP")
                            .font(.body.weight(.medium))
                        Text("Фирменный акцент приложения")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(SWPPStyle.orange)
                }
                .padding(.vertical, 3)
            } header: {
                Text("АКЦЕНТНЫЙ ЦВЕТ")
            }
        }
        .navigationTitle("Оформление")
        .navigationBarTitleDisplayMode(.inline)
        .tint(SWPPStyle.orange)
    }
}

// MARK: - Learning Preferences

private struct LearningPreferencesView: View {
    @AppStorage("swpp.dailyGoalMinutes") private var dailyGoalMinutes = 20

    private let goals = [10, 15, 20, 30, 45, 60]

    var body: some View {
        Form {
            Section {
                Picker("Время в день", selection: $dailyGoalMinutes) {
                    ForEach(goals, id: \.self) { minutes in
                        Text("\(minutes) минут").tag(minutes)
                    }
                }
                .pickerStyle(.inline)
            } header: {
                Text("ЕЖЕДНЕВНАЯ ЦЕЛЬ")
            } footer: {
                Text("Выбери комфортное время для занятий. Настройка сохраняется на этом устройстве.")
            }

            Section {
                HStack {
                    Label("Текущая цель", systemImage: "target")
                    Spacer()
                    Text("\(dailyGoalMinutes) мин / день")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Обучение")
        .navigationBarTitleDisplayMode(.inline)
        .tint(SWPPStyle.orange)
    }
}

// MARK: - About SWPP

private struct AboutSWPPView: View {
    private var appVersion: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "—"
        let build = info?["CFBundleVersion"] as? String ?? "—"
        return "\(version) (\(build))"
    }

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [SWPPStyle.amber, SWPPStyle.orange, SWPPStyle.coral],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 86, height: 86)

                Image(systemName: "swift")
                    .font(.system(size: 47))
                    .foregroundStyle(.white)
            }

            Text("SWPP")
                .font(.system(size: 30, weight: .bold))
                .tracking(2)

            Text("Учись. Практикуйся. Создавай.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Версия \(appVersion)")
                .font(.caption.monospaced())
                .foregroundStyle(.tertiary)

            Spacer()

            Text("Создано для изучения Swift и SwiftUI.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .navigationTitle("О приложении")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsScreen()
}
