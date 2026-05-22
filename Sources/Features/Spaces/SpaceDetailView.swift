import SwiftUI

struct SpaceDetailView: View {
    @EnvironmentObject private var appModel: AppModel
    let space: Space

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(AppTheme.Colors.panelSecondary.opacity(0.58))
                .frame(height: 180)
                .overlay(
                    VStack(spacing: 8) {
                        Image(systemName: "photo")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                        Text("封面照片")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                    }
                )

            Capsule()
                .fill(AppTheme.Colors.border)
                .frame(width: 44, height: 5)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)

            Text(space.category.uppercased())
                .font(.system(size: 11, weight: .medium))
                .tracking(1.8)
                .foregroundStyle(AppTheme.Colors.textSecondary)

            VStack(alignment: .leading, spacing: 8) {
                Text(space.name)
                    .font(.system(size: 28, weight: .regular, design: .serif))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                Text(space.designer)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }

            Text(space.note)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(AppTheme.Colors.textPrimary)

            HStack(spacing: 10) {
                MetaPill(title: "消费信息", value: space.costInfo)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(space.tags, id: \.self) { tag in
                        Text(tag)
                            .font(.system(size: 13, weight: .regular))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(AppTheme.Colors.panelSecondary.opacity(0.65))
                            .clipShape(Capsule())
                    }
                }
            }

            HStack {
                Label("\(space.city) · \(space.shortAddress)", systemImage: "mappin.and.ellipse")
                Spacer()
                Button(appModel.isFavorite(space) ? "已收藏" : "收藏") {
                    appModel.toggleFavorite(for: space)
                }
                    .buttonStyle(GhostButtonStyle())
            }
            .font(.system(size: 14, weight: .regular))
            .foregroundStyle(AppTheme.Colors.textSecondary)

            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(AppTheme.Colors.background)
    }
}

private struct MetaPill: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(AppTheme.Colors.textSecondary)
            Text(value)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(AppTheme.Colors.textPrimary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(AppTheme.Colors.panelSecondary.opacity(0.54))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

#Preview {
    SpaceDetailView(space: SpaceSeed.featured[0])
        .environmentObject(AppModel())
}
