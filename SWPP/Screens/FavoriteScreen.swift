import SwiftUI

struct FavoriteScreen: View {
    @AppStorage("swpp.favoriteModuleIDs") private var storedFavoriteIDs = ""
    @State private var selectedCategory: LearningCategory = .all

    private var favoriteIDs: Set<String> {
        Set(
            storedFavoriteIDs
                .split(separator: ",")
                .map(String.init)
        )
    }

    private var allFavoriteItems: [CardItem] {
        LearningCatalog.items.filter { favoriteIDs.contains($0.id) }
    }

    private var filteredItems: [CardItem] {
        allFavoriteItems.filter { item in
            selectedCategory == .all || item.category == selectedCategory
        }
    }

    private var completedCount: Int {
        allFavoriteItems.filter { $0.progress >= 1 }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    introduction

                    if allFavoriteItems.isEmpty {
                        emptyState
                    } else {
                        summary
                        categoryPicker
                        favoritesContent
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
            .navigationTitle("Избранное")
            .navigationBarTitleDisplayMode(.large)
            .animation(.snappy(duration: 0.25), value: storedFavoriteIDs)
            .animation(.snappy(duration: 0.25), value: selectedCategory)
        }
    }

    // MARK: - Introduction

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Сохранённые темы")
                .font(.title2.weight(.semibold))
                .tracking(-0.4)
                .foregroundStyle(.primary)

            Text("Модули, к которым ты хочешь вернуться.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Summary

    private var summary: some View {
        HStack(spacing: 14) {
            Image(systemName: "heart.fill")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(.orange)
                .frame(width: 46, height: 46)
                .background(
                    Color.orange.opacity(0.11),
                    in: RoundedRectangle(
                        cornerRadius: 14,
                        style: .continuous
                    )
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(moduleCountTitle(allFavoriteItems.count))
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)

                Text(completedCount == 0
                     ? "Продолжай обучение в своём темпе"
                     : "Завершено модулей: \(completedCount)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
        )
        .overlay {
            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
            .stroke(Color.primary.opacity(0.05), lineWidth: 1)
        }
    }

    // MARK: - Category Filter

    private var categoryPicker: some View {
        Picker("Категория", selection: $selectedCategory) {
            ForEach(LearningCategory.allCases) { category in
                Text(category.rawValue)
                    .tag(category)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityLabel("Фильтр избранных модулей")
    }

    // MARK: - Favorites List

    @ViewBuilder
    private var favoritesContent: some View {
        if filteredItems.isEmpty {
            ContentUnavailableView(
                "В этой категории пусто",
                systemImage: "line.3.horizontal.decrease.circle",
                description: Text("Выбери другую категорию или добавь сюда учебные модули.")
            )
            .frame(maxWidth: .infinity)
            .padding(.top, 12)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Твои модули")
                        .font(.title3.weight(.bold))
                        .tracking(-0.3)

                    Spacer()

                    Text("\(filteredItems.count)")
                        .font(.subheadline.weight(.medium).monospacedDigit())
                        .foregroundStyle(.tertiary)
                }

                LazyVStack(spacing: 12) {
                    ForEach(filteredItems) { item in
                        CardView(
                            item: item,
                            isFavorite: true
                        ) {
                            removeFavorite(item.id)
                        }
                        .transition(
                            .asymmetric(
                                insertion: .opacity.combined(with: .move(edge: .top)),
                                removal: .opacity.combined(with: .scale(scale: 0.96))
                            )
                        )
                    }
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Пока ничего нет", systemImage: "heart")
        } description: {
            Text("Добавляй учебные модули в избранное с помощью сердечка на карточке. Здесь они появятся для быстрого доступа.")
        }
        .padding(.top, 42)
    }

    // MARK: - Actions

    private func removeFavorite(_ id: String) {
        var updated = favoriteIDs
        updated.remove(id)
        storedFavoriteIDs = updated.sorted().joined(separator: ",")
    }

    private func moduleCountTitle(_ count: Int) -> String {
        let remainder10 = count % 10
        let remainder100 = count % 100

        let noun: String
        if remainder10 == 1 && remainder100 != 11 {
            noun = "модуль в избранном"
        } else if (2...4).contains(remainder10) && !(12...14).contains(remainder100) {
            noun = "модуля в избранном"
        } else {
            noun = "модулей в избранном"
        }

        return "\(count) \(noun)"
    }
}
