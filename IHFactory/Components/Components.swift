import SwiftUI

// MARK: - StatusBadge

struct StatusBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.caption2)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

// MARK: - SummaryCard

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(color)
                Spacer()
                Circle()
                    .fill(color.opacity(0.10))
                    .frame(width: 36, height: 36)
                    .overlay { Image(systemName: icon).font(.subheadline).foregroundStyle(color) }
            }
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(AppColors.primary)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
}

// MARK: - SectionHeader

struct SectionHeader: View {
    let title: String
    var action: String? = nil
    var onTap: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundStyle(AppColors.primary)
            Spacer()
            if let action = action {
                Button(action) { onTap?() }
                    .font(.subheadline)
                    .foregroundStyle(AppColors.accent)
            }
        }
    }
}

// MARK: - FilterChip

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? AppColors.accent : AppColors.cardBg)
                .foregroundStyle(isSelected ? .white : .secondary)
                .clipShape(Capsule())
        }
    }
}

// MARK: - TimelineView

struct TimelineView: View {
    let events: [OrderEvent]

    var sorted: [OrderEvent] {
        events.sorted { $0.date > $1.date }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(sorted.enumerated()), id: \.element.id) { index, event in
                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 0) {
                        ZStack {
                            Circle()
                                .fill(index == 0 ? AppColors.accent : AppColors.accent.opacity(0.15))
                                .frame(width: 14, height: 14)
                            if index == 0 {
                                Circle()
                                    .fill(.white)
                                    .frame(width: 6, height: 6)
                            }
                        }
                        if index < sorted.count - 1 {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 2)
                                .frame(minHeight: 44)
                        }
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(event.title)
                            .font(.subheadline.bold())
                            .foregroundStyle(index == 0 ? AppColors.accent : AppColors.primary)
                        if !event.eventDescription.isEmpty {
                            Text(event.eventDescription)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.caption2)
                            Text(event.date.brFormattedLong)
                                .font(.caption2)
                            Text("•")
                                .font(.caption2)
                            Text(event.createdBy)
                                .font(.caption2)
                        }
                        .foregroundStyle(.tertiary)
                    }
                    Spacer()
                }
                .padding(.bottom, index < sorted.count - 1 ? 0 : 8)
            }
        }
    }
}

// MARK: - OrderRowCard

struct OrderRowCard: View {
    let order: Order
    @EnvironmentObject var dataService: DataService

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: order.orderStatus.icon)
                        .font(.caption)
                        .foregroundStyle(order.orderStatus.color)
                    Text(order.orderNumber)
                        .font(.subheadline.bold())
                        .foregroundStyle(AppColors.primary)
                }
                Spacer()
                StatusBadge(text: order.orderStatus.rawValue, color: order.orderStatus.color)
            }
            HStack {
                Text(dataService.companyName(for: order.companyId))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(BRL.format(order.total))
                    .font(.subheadline.bold())
                    .foregroundStyle(AppColors.primary)
            }
            HStack {
                Text(order.createdAt.brFormatted)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Spacer()
                StatusBadge(text: order.financialStatus.rawValue, color: order.financialStatus.color)
            }
        }
        .padding()
        .background(AppColors.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
}

// MARK: - PrimaryButton

struct PrimaryButton: View {
    let title: String
    let icon: String?
    var color: Color = AppColors.accent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(color)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}

// MARK: - FormField

struct FormField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var isSecure = false
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            if isSecure {
                SecureField(placeholder, text: $text)
                    .padding()
                    .background(Color(UIColor.tertiarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                TextField(placeholder, text: $text)
                    .keyboardType(keyboardType)
                    .textInputAutocapitalization(autocapitalization)
                    .padding()
                    .background(Color(UIColor.tertiarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

// MARK: - LoadingOverlay

struct LoadingOverlay: View {
    let message: String

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 16) {
                ProgressView().tint(.white).scaleEffect(1.3)
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.white)
            }
            .padding(28)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        }
    }
}

// MARK: - EmptyStateView

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: icon)
                .font(.system(size: 52))
                .foregroundStyle(.tertiary)
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.secondary)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()
        }
    }
}
