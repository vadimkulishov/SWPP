import SwiftUI

struct SearchScreen: View {

    // MARK: - State

    @State private var searchText = ""
    @State private var selectedCategory: LearningCategory = .all

    @AppStorage("swpp.recentSearches")
    private var storedRecentSearches = ""

    private let items = LearningCatalog.items

    private let popularSearches = [
        "Переменные",
        "@State",
        "NavigationStack",
        "Анимации",
        "VStack",
        "Функции"
    ]

    // MARK: - Search Data

    private var normalizedQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var recentSearches: [String] {
        storedRecentSearches
            .split(separator: "\n")
            .map(String.init)
    }

    private var filteredItems: [CardItem] {
        items.filter { item in
            let matchesCategory = selectedCategory == .all
                || item.category == selectedCategory

            guard !normalizedQuery.isEmpty else {
                return matchesCategory
            }

            let matchesModule =
                item.title.localizedCaseInsensitiveContains(normalizedQuery)
                || item.subtitle.localizedCaseInsensitiveContains(normalizedQuery)
                || item.category.rawValue.localizedCaseInsensitiveContains(normalizedQuery)

            let matchesLesson = item.lessons.contains {
                $0.localizedCaseInsensitiveContains(normalizedQuery)
            }

            return matchesCategory && (matchesModule || matchesLesson)
        }
    }

    private var hasActiveSearch: Bool {
        !normalizedQuery.isEmpty
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if hasActiveSearch {
                        resultsHeader
                        categoryPicker
                        resultsContent
                    } else if selectedCategory != .all {
                        browseHeader
                        categoryPicker
                        resultsContent
                    } else {
                        discoveryContent
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 32)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
            .background(Color.primary.opacity(0.035))
            .scrollIndicators(.hidden)
            .navigationTitle("Поиск")
            .navigationBarTitleDisplayMode(.large)
            .searchable(
                text: $searchText,
                prompt: "Курсы, уроки и темы"
            )
            .searchSuggestions {
                if !recentSearches.isEmpty {
                    Section("Недавние запросы") {
                        ForEach(recentSearches, id: \.self) { query in
                            Button {
                                searchText = query
                            } label: {
                                Label(query, systemImage: "clock.arrow.circlepath")
                            }
                            .searchCompletion(query)
                        }
                    }
                }

                Section("Популярные темы") {
                    ForEach(popularSearches, id: \.self) { query in
                        Button {
                            searchText = query
                        } label: {
                            Label(query, systemImage: "magnifyingglass")
                        }
                        .searchCompletion(query)
                    }
                }
            }
            .onSubmit(of: .search) {
                saveRecentSearch(normalizedQuery)
            }
            .animation(.snappy(duration: 0.24), value: searchText)
            .animation(.snappy(duration: 0.24), value: selectedCategory)
        }
    }

    // MARK: - Discovery

    private var discoveryContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            introduction
            recentSearchesSection
            popularSearchesSection
            categoriesSection
        }
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Найди нужную тему")
                .font(.title2.weight(.semibold))
                .tracking(-0.4)
                .foregroundStyle(.primary)

            Text("Ищи по учебным модулям, отдельным урокам и технологиям Swift.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var recentSearchesSection: some View {
        Group {
            if !recentSearches.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        sectionTitle("Недавние запросы")

                        Spacer()

                        Button("Очистить") {
                            storedRecentSearches = ""
                        }
                        .font(.subheadline)
                        .foregroundStyle(.orange)
                    }

                    VStack(spacing: 0) {
                        ForEach(recentSearches.indices, id: \.self) { index in
                            let query = recentSearches[index]

                            Button {
                                searchText = query
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "clock.arrow.circlepath")
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundStyle(.secondary)
                                        .frame(width: 24)

                                    Text(query)
                                        .font(.subheadline)
                                        .foregroundStyle(.primary)

                                    Spacer()

                                    Image(systemName: "arrow.up.left")
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(.tertiary)
                                }
                                .padding(.vertical, 12)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if index < recentSearches.count - 1 {
                                Divider()
                                    .padding(.leading, 36)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .background(
                        .background,
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                    )
                }
            }
        }
    }

    private var popularSearchesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Популярные темы")

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 9),
                    GridItem(.flexible(), spacing: 9)
                ],
                alignment: .leading,
                spacing: 9
            ) {
                ForEach(popularSearches, id: \.self) { query in
                    Button {
                        searchText = query
                        saveRecentSearch(query)
                    } label: {
                        HStack(spacing: 9) {
                            Image(systemName: popularIcon(for: query))
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.orange)

                            Text(query)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.primary)
                                .lineLimit(1)

                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 13)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            .background,
                            in: RoundedRectangle(cornerRadius: 13, style: .continuous)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .stroke(Color.primary.opacity(0.045), lineWidth: 1)
                        }
                        .contentShape(RoundedRectangle(cornerRadius: 13))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Обзор направлений")

            VStack(spacing: 0) {
                categoryRow(
                    title: "Swift",
                    subtitle: "Основы языка и программирования",
                    symbol: "curlybraces",
                    tint: .orange,
                    category: .swift
                )

                sectionDivider

                categoryRow(
                    title: "SwiftUI",
                    subtitle: "Создание интерфейсов для Apple-платформ",
                    symbol: "rectangle.3.group",
                    tint: .purple,
                    category: .swiftUI
                )

                sectionDivider

                categoryRow(
                    title: "Практика",
                    subtitle: "Закрепление знаний в проектах",
                    symbol: "hammer.fill",
                    tint: .green,
                    category: .practice
                )
            }
            .background(
                Color(uiColor: .secondarySystemGroupedBackground),
                in: RoundedRectangle(cornerRadius: 17, style: .continuous)
            )
        }
    }

    private func categoryRow(
        title: String,
        subtitle: String,
        symbol: String,
        tint: Color,
        category: LearningCategory
    ) -> some View {
        Button {
            selectedCategory = category
        } label: {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 39, height: 39)
                    .background(
                        tint.opacity(0.11),
                        in: RoundedRectangle(cornerRadius: 11, style: .continuous)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Results

    private var resultsHeader: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Результаты поиска")
                    .font(.title3.weight(.bold))
                    .tracking(-0.3)

                Text("По запросу «\(normalizedQuery)»")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Text("\(filteredItems.count)")
                .font(.subheadline.weight(.medium).monospacedDigit())
                .foregroundStyle(.tertiary)
        }
    }

    private var browseHeader: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("\(selectedCategory.rawValue)")
                .font(.title2.weight(.semibold))
                .tracking(-0.4)

            Text("Материалы выбранного направления.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var categoryPicker: some View {
        Picker("Категория", selection: $selectedCategory) {
            ForEach(LearningCategory.allCases) { category in
                Text(category.rawValue)
                    .tag(category)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityLabel("Фильтр результатов поиска")
    }

    @ViewBuilder
    private var resultsContent: some View {
        if filteredItems.isEmpty {
            ContentUnavailableView {
                Label(
                    "Ничего не найдено",
                    systemImage: "magnifyingglass"
                )
            } description: {
                Text("Попробуй изменить запрос или выбрать другую категорию.")
            } actions: {
                Button("Очистить поиск") {
                    searchText = ""
                    selectedCategory = .all
                }
                .tint(.orange)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 16)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                if hasActiveSearch {
                    Text("Найденные материалы")
                        .font(.headline)
                }

                LazyVStack(spacing: 12) {
                    ForEach(filteredItems) { item in
                        NavigationLink {
                            ModuleDetailView(item: item)
                        } label: {
                            SearchResultRow(
                                item: item,
                                matchedLessons: matchingLessons(in: item)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func matchingLessons(in item: CardItem) -> [String] {
        guard hasActiveSearch else { return [] }

        return item.lessons.filter {
            $0.localizedCaseInsensitiveContains(normalizedQuery)
        }
    }

    // MARK: - Helpers

    private var sectionDivider: some View {
        Divider()
            .padding(.leading, 64)
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.headline.weight(.semibold))
            .tracking(-0.2)
            .foregroundStyle(.primary)
    }

    private func popularIcon(for query: String) -> String {
        switch query {
        case "Переменные": return "curlybraces"
        case "@State": return "slider.horizontal.3"
        case "NavigationStack": return "arrow.left.arrow.right"
        case "Анимации": return "sparkles"
        case "VStack": return "rectangle.3.group"
        default: return "function"
        }
    }

    private func saveRecentSearch(_ query: String) {
        let cleanedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedQuery.isEmpty else { return }

        var updated = recentSearches.filter {
            $0.localizedCaseInsensitiveCompare(cleanedQuery) != .orderedSame
        }

        updated.insert(cleanedQuery, at: 0)
        storedRecentSearches = updated.prefix(6).joined(separator: "\n")
    }
}

// MARK: - Search Result

private struct SearchResultRow: View {
    let item: CardItem
    let matchedLessons: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: item.systemImage)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(item.tint)
                    .frame(width: 43, height: 43)
                    .background(
                        item.tint.opacity(0.11),
                        in: RoundedRectangle(cornerRadius: 13, style: .continuous)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.category.rawValue.uppercased())
                        .font(.caption2.weight(.bold))
                        .tracking(0.8)
                        .foregroundStyle(item.tint)

                    Text(item.title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)

                    Text(item.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.tertiary)
                    .padding(.top, 5)
            }

            if !matchedLessons.isEmpty {
                Divider()

                VStack(alignment: .leading, spacing: 7) {
                    Text(matchedLessons.count == 1 ? "Найденный урок" : "Найденные уроки")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    ForEach(matchedLessons.prefix(2), id: \.self) { lesson in
                        HStack(spacing: 7) {
                            Image(systemName: "text.book.closed")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(item.tint)

                            Text(lesson)
                                .font(.caption)
                                .foregroundStyle(.primary)
                                .lineLimit(2)
                        }
                    }
                }
            }

            HStack(spacing: 7) {
                Image(systemName: "book.closed")
                    .foregroundStyle(item.tint)

                Text("\(item.lessonCount) уроков")

                Text("·")

                Text("\(item.estimatedMinutes) мин")

                Spacer()

                Text("\(Int(item.progress * 100))%")
                    .fontWeight(.semibold)
                    .monospacedDigit()

                Image(systemName: "arrow.up.right")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            .background,
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.primary.opacity(0.05), lineWidth: 1)
        }
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
