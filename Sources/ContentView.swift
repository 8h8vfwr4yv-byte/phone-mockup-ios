import SwiftUI
import PhotosUI
import Photos

struct ContentView: View {
    @State private var device: DeviceKind = .iPhone
    @State private var frameColor: FrameColor = .titanium
    @State private var background: BackgroundStyle = .ocean
    @State private var layout: LayoutStyle = .titleTop
    @State private var title: String = "全新登场"
    @State private var subtitle: String = "简洁 · 流畅 · 好用"
    @State private var screenshot: UIImage?
    @State private var pickerItem: PhotosPickerItem?
    @State private var showPicker = false
    @State private var savedMessage: String?
    @State private var renderedImage: UIImage?
    @State private var showShare = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    canvasPreview
                    controls
                }
                .padding()
            }
            .navigationTitle("手机套壳")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        exportImage()
                    } label: {
                        Label("导出", systemImage: "square.and.arrow.down")
                    }
                    .disabled(screenshot == nil)
                }
            }
            .photosPicker(isPresented: $showPicker, selection: $pickerItem, matching: .images)
            .onChange(of: pickerItem) { _, newItem in
                loadPicked(newItem)
            }
            .alert("完成", isPresented: Binding(
                get: { savedMessage != nil },
                set: { if $0 == false { savedMessage = nil } }
            )) {
                Button("好") { savedMessage = nil }
            } message: {
                Text(savedMessage ?? "")
            }
            .sheet(isPresented: $showShare) {
                if let img = renderedImage {
                    ShareSheet(items: [img])
                }
            }
        }
    }

    private var canvasPreview: some View {
        MockupCanvas(device: device,
                     frameColor: frameColor,
                     background: background,
                     layout: layout,
                     title: title,
                     subtitle: subtitle,
                     screenshot: screenshot)
            .aspectRatio(device.canvasPointSize.width / device.canvasPointSize.height, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: Color.black.opacity(0.18), radius: 12, x: 0, y: 6)
    }

    private var controls: some View {
        VStack(spacing: 16) {
            Button {
                showPicker = true
            } label: {
                Label(screenshot == nil ? "导入截图" : "换一张截图", systemImage: "photo.badge.plus")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)

            sectionCard(title: "设备", icon: "iphone") {
                Picker("设备", selection: $device) {
                    ForEach(DeviceKind.allCases) { d in
                        Text(d.rawValue).tag(d)
                    }
                }
                .pickerStyle(.segmented)
                Text("导出尺寸：" + device.exportLabel)
                    .font(.footnote)
                    .foregroundStyle(Color.secondary)
            }

            sectionCard(title: "机框颜色", icon: "paintpalette") {
                HStack(spacing: 10) {
                    ForEach(FrameColor.allCases) { c in
                        Button {
                            frameColor = c
                        } label: {
                            VStack(spacing: 4) {
                                Circle()
                                    .fill(c.gradient)
                                    .frame(width: 34, height: 34)
                                    .overlay(
                                        Circle().stroke(frameColor == c ? Color.accentColor : Color.clear, lineWidth: 2.5)
                                    )
                                Text(c.rawValue)
                                    .font(.caption2)
                                    .foregroundStyle(Color.primary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            sectionCard(title: "背景", icon: "square.fill.on.square.fill") {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(BackgroundStyle.allCases) { b in
                            Button {
                                background = b
                            } label: {
                                VStack(spacing: 4) {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(b.gradient)
                                        .frame(width: 46, height: 34)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                .stroke(background == b ? Color.accentColor : Color.clear, lineWidth: 2.5)
                                        )
                                    Text(b.rawValue)
                                        .font(.caption2)
                                        .foregroundStyle(Color.primary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            sectionCard(title: "排版与文字", icon: "textformat") {
                Picker("排版", selection: $layout) {
                    ForEach(LayoutStyle.allCases) { l in
                        Text(l.rawValue).tag(l)
                    }
                }
                .pickerStyle(.segmented)
                TextField("主标题", text: $title)
                    .textFieldStyle(.roundedBorder)
                TextField("副标题", text: $subtitle)
                    .textFieldStyle(.roundedBorder)
            }

            HStack(spacing: 12) {
                Button {
                    exportImage()
                } label: {
                    Label("保存到相册", systemImage: "square.and.arrow.down")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                .disabled(screenshot == nil)

                Button {
                    shareImage()
                } label: {
                    Label("分享", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                .disabled(screenshot == nil)
            }
        }
    }

    @ViewBuilder
    private func sectionCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.headline)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .glassEffect(in: .rect(cornerRadius: 16))
    }

    private func loadPicked(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let img = UIImage(data: data) {
                await MainActor.run { screenshot = img }
            }
        }
    }

    @MainActor
    private func renderCanvas() -> UIImage? {
        let canvas = MockupCanvas(device: device,
                                  frameColor: frameColor,
                                  background: background,
                                  layout: layout,
                                  title: title,
                                  subtitle: subtitle,
                                  screenshot: screenshot)
            .frame(width: device.canvasPointSize.width, height: device.canvasPointSize.height)
        let renderer = ImageRenderer(content: canvas)
        renderer.scale = device.renderScale
        return renderer.uiImage
    }

    private func exportImage() {
        guard let img = renderCanvas() else {
            savedMessage = "导出失败，请重试。"
            return
        }
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            DispatchQueue.main.async {
                if status == .authorized || status == .limited {
                    UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
                    savedMessage = "已按 \(device.exportLabel) 保存到相册。"
                } else {
                    savedMessage = "没有相册写入权限，请在系统设置里允许。"
                }
            }
        }
    }

    private func shareImage() {
        guard let img = renderCanvas() else { return }
        renderedImage = img
        showShare = true
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
