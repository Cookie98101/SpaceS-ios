import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var appModel: AppModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Metrics.sectionSpacing) {
                Text("收藏")
                    .font(.system(size: 32, weight: .regular, design: .serif))
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                FrostedPanel {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("会员")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                        Text("解锁城市策展、设计师索引、会员收藏和空间审核。")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundStyle(AppTheme.Colors.textPrimary)
                        Button("查看会员") {}
                            .buttonStyle(GhostButtonStyle())
                    }
                }

                FrostedPanel {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("收藏内容")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(AppTheme.Colors.textSecondary)

                        if favoriteSpaces.isEmpty {
                            Text("还没有收藏内容。你可以先在地图页收藏空间，慢慢建立自己的空间索引。")
                                .font(.system(size: 15, weight: .regular))
                                .foregroundStyle(AppTheme.Colors.textSecondary)
                        } else {
                            ForEach(favoriteSpaces) { space in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(space.name)
                                        .font(.system(size: 17, weight: .regular))
                                        .foregroundStyle(AppTheme.Colors.textPrimary)
                                    Text("\(space.designer)  ·  \(space.city)  ·  \(space.shortAddress)  ·  \(space.costInfo)")
                                        .font(.system(size: 13, weight: .regular))
                                        .foregroundStyle(AppTheme.Colors.textSecondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 4)
                            }
                        }
                    }
                }

                FrostedPanel {
                    VStack(alignment: .leading, spacing: 12) {
                        Link("用户协议", destination: URL(string: "https://example.com/agreement")!)
                        Link("隐私政策", destination: URL(string: "https://example.com/privacy")!)
                    }
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                }
            }
            .padding(16)
        }
        .background(AppTheme.Colors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private var favoriteSpaces: [Space] {
        appModel.spaces.filter { appModel.favoriteIDs.contains($0.id) }
    }
}

#Preview {
    NavigationStack {
        ProfileView()
            .environmentObject(AppModel())
    }
}
