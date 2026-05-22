import MapKit
import SwiftUI

struct MapHomeView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var locationService: LocationService
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 31.2304, longitude: 121.4737),
            span: MKCoordinateSpan(latitudeDelta: 7.5, longitudeDelta: 7.5)
        )
    )
    @State private var selectedSpace: Space?
    @State private var detailSpace: Space?
    @State private var isShowingUpload = false

    var body: some View {
        ZStack(alignment: .top) {
            AppTheme.Colors.background.ignoresSafeArea()

            Map(position: $cameraPosition) {
                UserAnnotation()

                ForEach(appModel.filteredSpaces) { space in
                    Annotation(space.name, coordinate: space.coordinate) {
                        Button {
                            selectedSpace = space
                        } label: {
                            MarkerToken(
                                initials: initials(from: space.designer),
                                isSelected: selectedSpace?.id == space.id,
                                isFavorite: appModel.isFavorite(space)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .mapStyle(.standard(elevation: .flat, emphasis: .muted, pointsOfInterest: .excludingAll, showsTraffic: false))
            .onAppear {
                if selectedSpace == nil {
                    selectedSpace = appModel.filteredSpaces.first
                }
                locationService.requestAccess()
            }

            LinearGradient(
                colors: [
                    AppTheme.Colors.mapVeil.opacity(0.16),
                    AppTheme.Colors.mapVeil.opacity(0.08),
                    AppTheme.Colors.mapVeil.opacity(0.14)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 14) {
                SearchHeaderView(
                    searchText: $appModel.searchText,
                    filterLabel: appModel.selectedFilter.label,
                    locationLabel: locationLabel
                )

                HStack {
                    Spacer()

                    VStack(spacing: 10) {
                        Button {
                            if let coordinate = locationService.lastLocation?.coordinate {
                                cameraPosition = .region(
                                    MKCoordinateRegion(
                                        center: coordinate,
                                        span: MKCoordinateSpan(latitudeDelta: 0.6, longitudeDelta: 0.6)
                                    )
                                )
                            } else {
                                recenterOnSelection()
                                locationService.requestAccess()
                            }
                        } label: {
                            ActionChip(title: "定位", systemImage: "location")
                        }
                        .buttonStyle(.plain)

                        Button {
                            appModel.cycleFilter()
                            selectedSpace = appModel.filteredSpaces.first
                            recenterOnSelection()
                        } label: {
                            ActionChip(title: appModel.selectedFilter.label, systemImage: "slider.horizontal.3")
                        }
                        .buttonStyle(.plain)

                        Button {
                            isShowingUpload = true
                        } label: {
                            ActionChip(title: "上传", systemImage: "plus")
                        }
                        .buttonStyle(.plain)
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)

            VStack {
                Spacer()

                if let selectedSpace {
                    MapSpaceCard(
                        space: selectedSpace,
                        isFavorite: appModel.isFavorite(selectedSpace),
                        onToggleFavorite: {
                            appModel.toggleFavorite(for: selectedSpace)
                        },
                        onOpenDetail: {
                            detailSpace = selectedSpace
                        }
                    )
                    .padding(.horizontal, 16)
                    .padding(.bottom, 14)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .animation(.easeInOut(duration: 0.22), value: selectedSpace?.id)
        .sheet(item: $detailSpace) { space in
            SpaceDetailView(space: space)
                .presentationDetents([.fraction(0.42), .medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isShowingUpload) {
            UploadSpaceView()
                .presentationDetents([.medium, .large])
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var locationLabel: String {
        switch locationService.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            return locationService.lastLocation == nil ? "已开启定位" : "附近空间"
        case .denied, .restricted:
            return "定位不可用"
        case .notDetermined:
            return "等待定位授权"
        @unknown default:
            return "定位状态未知"
        }
    }

    private func recenterOnSelection() {
        guard let focusSpace = selectedSpace ?? appModel.filteredSpaces.first else { return }
        cameraPosition = .region(
            MKCoordinateRegion(
                center: focusSpace.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 2.2, longitudeDelta: 2.2)
            )
        )
    }

    private func initials(from designer: String) -> String {
        designer
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
            .map(String.init)
            .joined()
            .uppercased()
    }
}

private struct SearchHeaderView: View {
    @Binding var searchText: String
    let filterLabel: String
    let locationLabel: String

    var body: some View {
        FrostedPanel {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(AppTheme.Colors.textSecondary)

                    TextField("", text: $searchText, prompt: Text("搜索城市、设计师、空间、标签"))
                        .font(.system(size: 15, weight: .regular))
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    Spacer()

                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(AppTheme.Colors.textSecondary)
                                .padding(8)
                                .background(AppTheme.Colors.panelSecondary.opacity(0.46))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }

                HStack(spacing: 10) {
                    Text(filterLabel)
                        .font(.system(size: 10, weight: .medium))
                        .tracking(1.8)
                        .foregroundStyle(AppTheme.Colors.textSecondary)

                    Text(locationLabel)
                        .font(.system(size: 10, weight: .regular))
                        .foregroundStyle(AppTheme.Colors.textSecondary)

                    if !searchText.isEmpty {
                        Text("搜索中")
                            .font(.system(size: 10, weight: .regular))
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                    }
                }
            }
        }
    }
}

private struct ActionChip: View {
    let title: String
    let systemImage: String

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.system(size: 12, weight: .medium))
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(minWidth: 76)
            .background(AppTheme.Colors.panel.opacity(0.72))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(AppTheme.Colors.border, lineWidth: 1))
            .foregroundStyle(AppTheme.Colors.textPrimary)
    }
}

private struct MarkerToken: View {
    let initials: String
    let isSelected: Bool
    let isFavorite: Bool

    var body: some View {
        VStack(spacing: 6) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(isSelected ? AppTheme.Colors.textPrimary : AppTheme.Colors.marker.opacity(0.88))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Text(initials)
                            .font(.system(size: 11, weight: .medium, design: .serif))
                            .foregroundStyle(AppTheme.Colors.background)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .stroke(AppTheme.Colors.border.opacity(isSelected ? 0.4 : 0.8), lineWidth: 1)
                    )

                if isFavorite {
                    Circle()
                        .fill(AppTheme.Colors.background)
                        .frame(width: 16, height: 16)
                        .overlay(
                            Image(systemName: "heart.fill")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundStyle(AppTheme.Colors.textPrimary)
                        )
                        .offset(x: 4, y: -4)
                }
            }

            Rectangle()
                .fill(AppTheme.Colors.marker)
                .frame(width: 1, height: 14)
        }
        .shadow(color: Color.black.opacity(isSelected ? 0.12 : 0.06), radius: isSelected ? 10 : 5, y: 3)
    }
}

private struct MapSpaceCard: View {
    let space: Space
    let isFavorite: Bool
    let onToggleFavorite: () -> Void
    let onOpenDetail: () -> Void

    var body: some View {
        FrostedPanel {
            VStack(alignment: .leading, spacing: 16) {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppTheme.Colors.panelSecondary.opacity(0.58))
                    .frame(height: 120)
                    .overlay(
                        VStack(spacing: 8) {
                            Image(systemName: "photo")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(AppTheme.Colors.textSecondary)
                            Text("封面照片")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundStyle(AppTheme.Colors.textSecondary)
                        }
                    )

                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(space.category.uppercased())
                            .font(.system(size: 10, weight: .medium))
                            .tracking(1.8)
                            .foregroundStyle(AppTheme.Colors.textSecondary)

                        Text(space.name)
                            .font(.system(size: 24, weight: .regular, design: .serif))
                            .foregroundStyle(AppTheme.Colors.textPrimary)

                        Text(space.designer)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                    }

                    Spacer()

                    Button(action: onToggleFavorite) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(AppTheme.Colors.textPrimary)
                            .padding(11)
                            .background(AppTheme.Colors.panelSecondary.opacity(0.62))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }

                Text(space.note)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .lineLimit(2)

                HStack(spacing: 10) {
                    Label(space.shortAddress, systemImage: "mappin.and.ellipse")
                    Text(space.city)
                }
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(AppTheme.Colors.textSecondary)

                HStack(spacing: 10) {
                    MetaPill(title: "消费信息", value: space.costInfo)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(space.tags, id: \.self) { tag in
                            Text(tag)
                                .font(.system(size: 11, weight: .regular))
                                .padding(.horizontal, 9)
                                .padding(.vertical, 6)
                                .background(AppTheme.Colors.panelSecondary.opacity(0.66))
                                .clipShape(Capsule())
                        }
                    }
                }

                HStack {
                    Button("查看详情", action: onOpenDetail)
                        .buttonStyle(GhostButtonStyle())
                    Spacer()
                }
            }
        }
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
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(AppTheme.Colors.textPrimary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(AppTheme.Colors.panelSecondary.opacity(0.54))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

#Preview {
    NavigationStack {
        MapHomeView()
            .environmentObject(AppModel())
            .environmentObject(LocationService())
    }
}
