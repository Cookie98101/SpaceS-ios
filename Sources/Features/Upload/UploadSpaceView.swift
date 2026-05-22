import SwiftUI

struct UploadSpaceView: View {
    private static let suggestedTags = [
        "室内",
        "室外",
        "适合拍照",
        "适合独处",
        "适合久坐",
        "有咖啡",
        "有展览",
        "建筑改造",
        "混凝土",
        "木质",
        "自然采光",
        "预约制"
    ]

    @EnvironmentObject private var appModel: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var coverImageData: Data?
    @State private var designerName = ""
    @State private var spaceName = ""
    @State private var cityName = "上海"
    @State private var shortAddress = ""
    @State private var costInfo = ""
    @State private var note = ""
    @State private var category: AppModel.CategoryFilter = .gallery
    @State private var selectedTags: Set<String> = ["室内", "适合拍照"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("提交空间")
                        .font(.system(size: 30, weight: .regular, design: .serif))
                        .foregroundStyle(AppTheme.Colors.textPrimary)

                    Text("提交一张图、一句判断和最基本的空间信息。")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundStyle(AppTheme.Colors.textSecondary)

                    VStack(spacing: 12) {
                        ImagePickerField(imageData: $coverImageData)
                        MinimalField(title: "空间名称", text: $spaceName)
                        MinimalField(title: "设计师 / 事务所", text: $designerName)
                        MinimalField(title: "城市", text: $cityName)
                        MinimalField(title: "简地址", text: $shortAddress, prompt: "例如 西岸 / 东城 / 南山")
                        MinimalField(title: "消费信息", text: $costInfo, prompt: "例如 免费 / 门票 ¥30 / 人均 ¥68")
                        MinimalField(title: "一句描述", text: $note, prompt: "例如 材料克制，入口被拉长")
                        Picker("类型", selection: $category) {
                            ForEach(AppModel.CategoryFilter.allCases.filter { $0 != .all }, id: \.self) { category in
                                Text(category.label).tag(category)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("空间标签")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(AppTheme.Colors.textSecondary)

                        Text("不要完全交给用户自由发挥。先用预设标签，后续再做审核合并。")
                            .font(.system(size: 13, weight: .regular))
                            .foregroundStyle(AppTheme.Colors.textSecondary)

                        FlexibleTagCloud(tags: Self.suggestedTags, selection: $selectedTags)
                    }

                    Button("提交审核") {
                        appModel.addSubmittedSpace(
                            .init(
                                coverImageData: coverImageData,
                                name: normalized(spaceName, fallback: "未命名空间"),
                                designer: normalized(designerName, fallback: "未知事务所"),
                                city: normalized(cityName, fallback: "未知城市"),
                                shortAddress: normalized(shortAddress, fallback: "待补充"),
                                category: category,
                                tags: Array(selectedTags).sorted(),
                                costInfo: normalized(costInfo, fallback: "待补充"),
                                note: normalized(note, fallback: "由用户上传，等待审核。")
                            )
                        )
                        dismiss()
                    }
                    .buttonStyle(GhostButtonStyle())
                }
                .padding(20)
            }
            .background(AppTheme.Colors.background)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") {
                        dismiss()
                    }
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                }
            }
        }
    }

    private func normalized(_ value: String, fallback: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : trimmed
    }
}

private struct MinimalField: View {
    let title: String
    @Binding var text: String
    var prompt: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(AppTheme.Colors.textSecondary)

            TextField("", text: $text, prompt: Text(prompt ?? "请输入\(title)"))
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
                .background(AppTheme.Colors.panel.opacity(0.88))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(AppTheme.Colors.border, lineWidth: 1)
                )
        }
    }
}

private struct ImagePickerField: View {
    @Binding var imageData: Data?

    var body: some View {
        Button {
            imageData = Data()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Text("封面照片")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                Text(imageData == nil ? "添加一张封面图" : "已添加封面图")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 18)
                    .background(AppTheme.Colors.panel.opacity(0.88))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(AppTheme.Colors.border, lineWidth: 1)
                    )
            }
        }
        .buttonStyle(.plain)
    }
}

private struct FlexibleTagCloud: View {
    let tags: [String]
    @Binding var selection: Set<String>

    private let columns = [GridItem(.adaptive(minimum: 88), spacing: 10)]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
            ForEach(tags, id: \.self) { tag in
                Button {
                    if selection.contains(tag) {
                        selection.remove(tag)
                    } else {
                        selection.insert(tag)
                    }
                } label: {
                    Text(tag)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(selection.contains(tag) ? AppTheme.Colors.background : AppTheme.Colors.textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(selection.contains(tag) ? AppTheme.Colors.textPrimary : AppTheme.Colors.panel.opacity(0.86))
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(AppTheme.Colors.border, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    UploadSpaceView()
        .environmentObject(AppModel())
}
