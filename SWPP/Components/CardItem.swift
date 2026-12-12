import SwiftUI

enum LearningCategory: String, CaseIterable, Identifiable, Hashable {
    case all = "Все"
    case swift = "Swift"
    case swiftUI = "SwiftUI"
    case practice = "Практика"

    var id: String { rawValue }
}

struct CardItem: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let category: LearningCategory
    let systemImage: String
    let tint: Color
    let lessons: [String]
    let completedLessons: Int
    let estimatedMinutes: Int

    var lessonCount: Int {
        lessons.count
    }

    var progress: Double {
        guard lessonCount > 0 else { return 0 }
        return min(Double(completedLessons) / Double(lessonCount), 1)
    }

    var nextLessonTitle: String {
        guard completedLessons < lessonCount else {
            return "Раздел завершён"
        }

        return lessons[completedLessons]
    }
}
