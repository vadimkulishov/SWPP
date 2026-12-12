import SwiftUI

struct CardView: View {
    let item: CardItem
    let isFavorite: Bool
    let onFavoriteTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: item.systemImage)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(item.tint)
                    .frame(width: 42, height: 42)
                    .background(
                        item.tint.opacity(0.11),
                        in: RoundedRectangle(
                            cornerRadius: 12,
                            style: .continuous
                        )
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text(item.category.rawValue)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(item.tint)

                    Text("\(item.lessonCount) уроков · \(item.estimatedMinutes) мин")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                Button(action: onFavoriteTap) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(isFavorite ? Color.red : Color.secondary)
                        .contentTransition(.symbolEffect(.replace))
                        .frame(width: 38, height: 38)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    isFavorite ? "Убрать из избранного" : "Добавить в избранное"
                )
            }

            NavigationLink {
                ModuleDetailView(item: item)
            } label: {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top, spacing: 10) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(item.title)
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(.primary)
                                .accessibilityAddTraits(.isHeader)

                            Text(item.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.leading)
                                .lineLimit(2)
                        }

                        Spacer(minLength: 4)

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.tertiary)
                            .padding(.top, 3)
                    }

                    HStack(spacing: 10) {
                        ProgressView(value: item.progress)
                            .tint(item.tint)

                        Text("\(Int(item.progress * 100))%")
                            .font(.caption.weight(.medium).monospacedDigit())
                            .foregroundStyle(.secondary)
                            .frame(minWidth: 34, alignment: .trailing)
                    }

                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle")
                            .foregroundStyle(item.tint)

                        Text("\(item.completedLessons) из \(item.lessonCount) уроков")
                            .foregroundStyle(.secondary)

                        Spacer()

                        Text(item.completedLessons == item.lessonCount ? "Завершено" : "Открыть")
                            .fontWeight(.semibold)
                            .foregroundStyle(item.tint)
                    }
                    .font(.caption)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(16)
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
            .stroke(Color.primary.opacity(0.055), lineWidth: 1)
        }
        .sensoryFeedback(.selection, trigger: isFavorite)
    }
}
