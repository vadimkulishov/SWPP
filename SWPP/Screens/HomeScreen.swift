import SwiftUI

struct HomeScreen: View {
    @State private var selectedCategory: LearningCategory = .all

    // Избранное хранится между запусками приложения.
    @AppStorage("swpp.favoriteModuleIDs") private var storedFavoriteIDs = ""

    // Общий каталог используется также экраном избранного.
    private let items = LearningCatalog.items

    private var favoriteIDs: Set<String> {
        Set(
            storedFavoriteIDs
                .split(separator: ",")
                .map(String.init)
        )
    }

    private var filteredItems: [CardItem] {
        items.filter { item in
            selectedCategory == .all || item.category == selectedCategory
        }
    }

    private var continueItem: CardItem {
        items.first(where: {
            $0.completedLessons > 0 && $0.completedLessons < $0.lessonCount
        }) ?? items[0]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    introduction
                    continueLearningCard
                    moduleSectionHeader
                    categoryPicker

                    LazyVStack(spacing: 12) {
                        ForEach(filteredItems) { item in
                            CardView(
                                item: item,
                                isFavorite: favoriteIDs.contains(item.id)
                            ) {
                                toggleFavorite(item.id)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 32)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .scrollIndicators(.hidden)
            .navigationTitle("Главная")
            .navigationBarTitleDisplayMode(.large)
            // Поиск и избранное находятся в отдельных вкладках TabView.
            // Поэтому на главной нет .searchable и верхних toolbar-кнопок.
            .animation(.snappy(duration: 0.25), value: selectedCategory)
        }
    }

    // MARK: - Introduction

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Твой путь в разработке")
                .font(.title2.weight(.semibold))
                .tracking(-0.4)
                .foregroundStyle(.primary)

            Text("Изучай Swift и SwiftUI в удобном темпе.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Continue Learning

    private var continueLearningCard: some View {
        let item = continueItem

        return NavigationLink {
            ModuleDetailView(item: item)
        } label: {
            VStack(alignment: .leading, spacing: 15) {
                HStack(spacing: 12) {
                    Image(systemName: "swift")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(.orange)
                        .frame(width: 44, height: 44)
                        .background(
                            Color.orange.opacity(0.12),
                            in: RoundedRectangle(
                                cornerRadius: 13,
                                style: .continuous
                            )
                        )

                    VStack(alignment: .leading, spacing: 3) {
                        Text("ПРОДОЛЖИТЬ ОБУЧЕНИЕ")
                            .font(.caption2.weight(.bold))
                            .tracking(0.9)
                            .foregroundStyle(.secondary)

                        Text(item.title)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.primary)
                    }

                    Spacer(minLength: 8)

                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                }

                Text("Следующий урок · \(item.nextLessonTitle)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ProgressView(value: item.progress)
                    .tint(.orange)

                HStack {
                    Text("\(item.completedLessons) из \(item.lessonCount) уроков")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text("Продолжить")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.orange)
                }
            }
            .padding(17)
            .background(
                Color(uiColor: .secondarySystemGroupedBackground),
                in: RoundedRectangle(
                    cornerRadius: 20,
                    style: .continuous
                )
            )
            .overlay {
                RoundedRectangle(
                    cornerRadius: 20,
                    style: .continuous
                )
                .stroke(Color.primary.opacity(0.055), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Modules

    private var moduleSectionHeader: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Учебная программа")
                    .font(.title2.weight(.bold))
                    .tracking(-0.4)
                    .foregroundStyle(.primary)

                Text("Выбери тему для следующего занятия")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            Text("\(filteredItems.count)")
                .font(.subheadline.weight(.medium).monospacedDigit())
                .foregroundStyle(.tertiary)
        }
        .accessibilityElement(children: .combine)
    }

    private var categoryPicker: some View {
        Picker("Категория", selection: $selectedCategory) {
            ForEach(LearningCategory.allCases) { category in
                Text(category.rawValue)
                    .tag(category)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityLabel("Фильтр учебных модулей")
    }

    // MARK: - Favorites

    private func toggleFavorite(_ id: String) {
        var updated = favoriteIDs

        if updated.contains(id) {
            updated.remove(id)
        } else {
            updated.insert(id)
        }

        storedFavoriteIDs = updated.sorted().joined(separator: ",")
    }
}
