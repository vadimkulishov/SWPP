import SwiftUI

struct TabViews: View {
    @State private var selectedTab = 0

    @AppStorage("swpp.appearance") private var appearance = SWPPAppearance.system.rawValue
    @AppStorage("swpp.hapticsEnabled") private var hapticsEnabled = true

    private var appColorScheme: ColorScheme? {
        SWPPAppearance(rawValue: appearance)?.colorScheme
    }

    var body: some View {
        Group {
            if #available(iOS 26.0, *) {
                tabContent
                    .tabViewSearchActivation(.searchTabSelection)
            } else {
                tabContent
            }
        }
        .preferredColorScheme(appColorScheme)
        .tint(Color(red: 0.96, green: 0.39, blue: 0.13))
    }

    private var tabContent: some View {
        TabView(selection: $selectedTab) {
            // Главная
            Tab(value: 0) {
                HomeScreen()
            } label: {
                Image(systemName: "house")
                    .accessibilityLabel("Главная")
            }

            // Избранное
            Tab(value: 1) {
                FavoriteScreen()
            } label: {
                Image(systemName: "heart")
                    .accessibilityLabel("Избранное")
            }

            // Профиль
            Tab(value: 2) {
                AccountScreen()
            } label: {
                Image(systemName: "person")
                    .accessibilityLabel("Профиль")
            }

            // Настройки
            Tab(value: 3) {
                SettingsScreen()
            } label: {
                Image(systemName: "gearshape.fill")
                    .accessibilityLabel("Настройки")
            }

            // Отдельная системная кнопка поиска
            Tab(value: 4, role: .search) {
                SearchScreen()
            }
        }
        .sensoryFeedback(trigger: selectedTab) { _, _ in
            hapticsEnabled ? .selection : nil
        }
    }
}
