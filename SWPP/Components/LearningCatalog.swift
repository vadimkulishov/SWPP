import SwiftUI

/// Единый каталог учебных модулей, используемый главной страницей,
/// поиском и экраном избранного.
enum LearningCatalog {
    static let items: [CardItem] = [
        .init(
            id: "swift-basics",
            title: "Основы Swift",
            subtitle: "Переменные, типы данных, условия, циклы и функции.",
            category: .swift,
            systemImage: "curlybraces",
            tint: .orange,
            lessons: [
                "Переменные и константы",
                "Типы данных и преобразования",
                "Условия if и switch",
                "Циклы for и while",
                "Функции и параметры"
            ],
            completedLessons: 2,
            estimatedMinutes: 45
        ),
        .init(
            id: "swiftui-basics",
            title: "SwiftUI с нуля",
            subtitle: "Создание экранов, View, модификаторы и композиция интерфейса.",
            category: .swiftUI,
            systemImage: "rectangle.3.group",
            tint: .purple,
            lessons: [
                "Как устроен SwiftUI",
                "Текст, изображения и SF Symbols",
                "Stacks: VStack, HStack и ZStack",
                "Модификаторы и оформление",
                "Создание собственных View"
            ],
            completedLessons: 1,
            estimatedMinutes: 55
        ),
        .init(
            id: "state-and-data",
            title: "Состояние и данные",
            subtitle: "State, Binding, Observable и обновление интерфейса.",
            category: .swiftUI,
            systemImage: "arrow.triangle.2.circlepath",
            tint: .blue,
            lessons: [
                "Что такое состояние интерфейса",
                "@State на практике",
                "Передача данных через @Binding",
                "Observable и @Observable",
                "Обновление интерфейса"
            ],
            completedLessons: 0,
            estimatedMinutes: 40
        ),
        .init(
            id: "navigation",
            title: "Навигация",
            subtitle: "NavigationStack, NavigationLink и маршруты приложения.",
            category: .swiftUI,
            systemImage: "arrow.left.arrow.right",
            tint: .teal,
            lessons: [
                "Основы NavigationStack",
                "Переходы через NavigationLink",
                "Передача данных между экранами",
                "Toolbar и заголовки",
                "Управление путём навигации"
            ],
            completedLessons: 0,
            estimatedMinutes: 35
        ),
        .init(
            id: "animations",
            title: "Анимации SwiftUI",
            subtitle: "Spring, переходы, symbolEffect и интерактивные движения.",
            category: .swiftUI,
            systemImage: "sparkles",
            tint: .pink,
            lessons: [
                "Как работает animation",
                "Анимация состояния",
                "Spring и плавность движения",
                "Переходы между экранами",
                "Анимация SF Symbols"
            ],
            completedLessons: 0,
            estimatedMinutes: 40
        ),
        .init(
            id: "practice-app",
            title: "Практика: мини-приложение",
            subtitle: "Объедини изученные инструменты в небольшом проекте.",
            category: .practice,
            systemImage: "hammer.fill",
            tint: .green,
            lessons: [
                "Планирование экранов",
                "Создание интерфейса",
                "Добавление состояния",
                "Настройка навигации",
                "Полировка и проверка приложения"
            ],
            completedLessons: 0,
            estimatedMinutes: 70
        )
    ]
}
