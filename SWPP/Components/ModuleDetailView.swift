import SwiftUI

struct ModuleDetailView: View {
    let item: CardItem

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Module introduction
                VStack(alignment: .leading, spacing: 14) {
                    Image(systemName: item.systemImage)
                        .font(.system(size: 27, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 64, height: 64)
                        .background(
                            LinearGradient(
                                colors: [item.tint, item.tint.opacity(0.72)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: RoundedRectangle(cornerRadius: 19, style: .continuous)
                        )

                    Text(item.category.rawValue.uppercased())
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .foregroundStyle(item.tint)

                    Text(item.title)
                        .font(.largeTitle.weight(.bold))
                        .accessibilityAddTraits(.isHeader)

                    Text(item.subtitle)
                        .font(.body)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 16) {
                        Label("\(item.lessonCount) уроков", systemImage: "book.closed")
                        Label("\(item.estimatedMinutes) мин", systemImage: "clock")
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                }

                // Progress
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Твой прогресс")
                            .font(.headline)

                        Spacer()

                        Text("\(item.completedLessons)/\(item.lessonCount)")
                            .font(.subheadline.weight(.semibold).monospacedDigit())
                            .foregroundStyle(item.tint)
                    }

                    ProgressView(value: item.progress)
                        .tint(item.tint)
                }
                .padding(18)
                .background(
                    .background,
                    in: RoundedRectangle(cornerRadius: 20, style: .continuous)
                )

                // Lesson outline
                VStack(alignment: .leading, spacing: 12) {
                    Text("Содержание")
                        .font(.title3.weight(.bold))

                    ForEach(item.lessons.indices, id: \.self) { index in
                        HStack(spacing: 13) {
                            Text(String(format: "%02d", index + 1))
                                .font(.caption.weight(.bold).monospacedDigit())
                                .foregroundStyle(item.tint)
                                .frame(width: 34, height: 34)
                                .background(item.tint.opacity(0.10), in: Circle())

                            Text(item.lessons[index])
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.primary)

                            Spacer(minLength: 5)

                            Image(
                                systemName: index < item.completedLessons
                                    ? "checkmark.circle.fill"
                                    : "circle"
                            )
                            .foregroundStyle(
                                index < item.completedLessons ? item.tint : Color.secondary.opacity(0.45)
                            )
                        }
                        .padding(13)
                        .background(
                            .background,
                            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                        )
                    }
                }

                Text("Это структура учебного раздела. Теорию, примеры кода и упражнения можно постепенно добавлять к каждому уроку.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
            }
            .padding(20)
        }
        .background(Color.primary.opacity(0.035))
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
