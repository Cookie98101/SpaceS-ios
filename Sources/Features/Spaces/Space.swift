import Foundation
import MapKit

struct Space: Identifiable, Hashable {
    let id: UUID
    let coverImageData: Data?
    let name: String
    let designer: String
    let city: String
    let shortAddress: String
    let category: String
    let tags: [String]
    let costInfo: String
    let note: String
    let coordinate: CLLocationCoordinate2D

    init(
        id: UUID = UUID(),
        coverImageData: Data? = nil,
        name: String,
        designer: String,
        city: String,
        shortAddress: String,
        category: String,
        tags: [String],
        costInfo: String,
        note: String,
        coordinate: CLLocationCoordinate2D
    ) {
        self.id = id
        self.coverImageData = coverImageData
        self.name = name
        self.designer = designer
        self.city = city
        self.shortAddress = shortAddress
        self.category = category
        self.tags = tags
        self.costInfo = costInfo
        self.note = note
        self.coordinate = coordinate
    }

    static func == (lhs: Space, rhs: Space) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

enum SpaceSeed {
    static let featured: [Space] = [
        Space(
            coverImageData: nil,
            name: "桥廊空间",
            designer: "Atelier Jun",
            city: "上海",
            shortAddress: "西岸",
            category: "画廊",
            tags: ["适合独处", "混凝土", "室内"],
            costInfo: "免费 / 人均 ¥45",
            note: "材料表达克制，入口动线被刻意拉长。",
            coordinate: CLLocationCoordinate2D(latitude: 31.2304, longitude: 121.4737)
        ),
        Space(
            coverImageData: nil,
            name: "北院",
            designer: "Studio HAO",
            city: "北京",
            shortAddress: "东城",
            category: "庭院",
            tags: ["室外", "砖材", "适合拍照"],
            costInfo: "门票 ¥30 / 人均 ¥58",
            note: "庭院尺度明确，动线清晰，表面处理偏冷静。",
            coordinate: CLLocationCoordinate2D(latitude: 39.9042, longitude: 116.4074)
        ),
        Space(
            coverImageData: nil,
            name: "灰房书店",
            designer: "Office For Rooms",
            city: "杭州",
            shortAddress: "西湖",
            category: "书店",
            tags: ["适合久坐", "木质", "有咖啡"],
            costInfo: "免费 / 人均 ¥72",
            note: "适合慢逛和久坐停留，整体更偏安静阅读感。",
            coordinate: CLLocationCoordinate2D(latitude: 30.2741, longitude: 120.1551)
        ),
        Space(
            coverImageData: nil,
            name: "白盒展厅",
            designer: "Line Atelier",
            city: "深圳",
            shortAddress: "南山",
            category: "展馆",
            tags: ["展览中", "留白强", "适合拍照"],
            costInfo: "门票 ¥50 / 人均 ¥66",
            note: "空间边界处理得很干净，适合围绕展览做停留。",
            coordinate: CLLocationCoordinate2D(latitude: 22.5431, longitude: 114.0579)
        ),
        Space(
            coverImageData: nil,
            name: "层间",
            designer: "Room Unit",
            city: "成都",
            shortAddress: "锦江",
            category: "复合空间",
            tags: ["有咖啡", "适合独处", "适合约会"],
            costInfo: "免费 / 人均 ¥54",
            note: "书店、展陈和咖啡混合在同一动线里，停留体验完整。",
            coordinate: CLLocationCoordinate2D(latitude: 30.5728, longitude: 104.0668)
        )
    ]
}
