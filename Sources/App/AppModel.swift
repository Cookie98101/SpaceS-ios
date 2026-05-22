import Foundation
import Combine
import MapKit

final class AppModel: ObservableObject {
    struct SpaceDraft {
        let coverImageData: Data?
        let name: String
        let designer: String
        let city: String
        let shortAddress: String
        let category: CategoryFilter
        let tags: [String]
        let costInfo: String
        let note: String
    }

    enum CategoryFilter: String, CaseIterable {
        case all = "全部"
        case gallery = "画廊"
        case museum = "展馆"
        case courtyard = "庭院"
        case bookstore = "书店"
        case hybrid = "复合空间"

        var label: String { rawValue }
    }

    @Published var spaces: [Space] = SpaceSeed.featured
    @Published var favoriteIDs: Set<UUID> = []
    @Published var selectedFilter: CategoryFilter = .all
    @Published var searchText: String = ""

    var filteredSpaces: [Space] {
        spaces.filter { space in
            let matchesCategory = selectedFilter == .all || space.category == selectedFilter.rawValue
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return matchesCategory }
            let searchable = [
                space.name,
                space.designer,
                space.city,
                space.shortAddress,
                space.category,
                space.tags.joined(separator: " "),
                space.costInfo,
                space.note
            ].joined(separator: " ")
            return matchesCategory && searchable.localizedCaseInsensitiveContains(query)
        }
    }

    func toggleFavorite(for space: Space) {
        if favoriteIDs.contains(space.id) {
            favoriteIDs.remove(space.id)
        } else {
            favoriteIDs.insert(space.id)
        }
    }

    func isFavorite(_ space: Space) -> Bool {
        favoriteIDs.contains(space.id)
    }

    func cycleFilter() {
        let allCases = CategoryFilter.allCases
        guard let index = allCases.firstIndex(of: selectedFilter) else {
            selectedFilter = .all
            return
        }
        let nextIndex = allCases.index(after: index)
        selectedFilter = nextIndex == allCases.endIndex ? .all : allCases[nextIndex]
    }

    func addSubmittedSpace(_ draft: SpaceDraft) {
        let fallback = spaces.first?.coordinate ?? CLLocationCoordinate2D(latitude: 31.2304, longitude: 121.4737)
        let drift = Double(spaces.count) * 0.03
        let newSpace = Space(
            coverImageData: draft.coverImageData,
            name: draft.name,
            designer: draft.designer,
            city: draft.city,
            shortAddress: draft.shortAddress,
            category: draft.category == .all ? CategoryFilter.gallery.rawValue : draft.category.rawValue,
            tags: draft.tags.isEmpty ? ["待审核", "用户上传"] : draft.tags,
            costInfo: draft.costInfo,
            note: draft.note,
            coordinate: CLLocationCoordinate2D(latitude: fallback.latitude + drift, longitude: fallback.longitude + drift)
        )
        spaces.insert(newSpace, at: 0)
    }
}
