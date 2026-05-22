import SwiftUI

struct RootView: View {
    @StateObject private var appModel = AppModel()
    @StateObject private var locationService = LocationService()

    var body: some View {
        TabView {
            NavigationStack {
                MapHomeView()
            }
            .tabItem {
                Label("地图", systemImage: "map")
            }

            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label("收藏", systemImage: "bookmark")
            }
        }
        .tint(AppTheme.Colors.accent)
        .preferredColorScheme(.light)
        .toolbarBackground(AppTheme.Colors.background.opacity(0.96), for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.light, for: .tabBar)
        .environmentObject(appModel)
        .environmentObject(locationService)
    }
}

#Preview {
    RootView()
}
