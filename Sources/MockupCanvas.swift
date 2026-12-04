import SwiftUI

/// The composed marketing canvas: background, title and a drawn device frame
/// holding the user's screenshot. Rendered both on screen and for export.
struct MockupCanvas: View {
    var device: DeviceKind
    var frameColor: FrameColor
    var background: BackgroundStyle
    var layout: LayoutStyle
    var title: String
    var subtitle: String
    var screenshot: UIImage?

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                background.gradient
                content(width: w, height: h)
            }
        }
    }

    @ViewBuilder
    private func content(width w: CGFloat, height h: CGFloat) -> some View {
        let deviceWidth = deviceWidth(for: w, height: h)
        let deviceHeight = deviceWidth / device.deviceAspect
        VStack(spacing: h * 0.03) {
            if layout == .titleTop {
                titleBlock(width: w)
            }
            DeviceFrame(device: device, frameColor: frameColor, screenshot: screenshot)
                .frame(width: deviceWidth, height: deviceHeight)
                .shadow(color: Color.black.opacity(0.35), radius: w * 0.04, x: 0, y: w * 0.02)
            if layout == .titleBottom {
                titleBlock(width: w)
            }
        }
        .frame(width: w, height: h)
        .padding(.vertical, h * 0.045)
    }

    private func deviceWidth(for w: CGFloat, height h: CGFloat) -> CGFloat {
        switch device {
        case .iPhone:
            return min(w * 0.8, h * 0.8 * device.deviceAspect)
        case .iPad:
            return min(w * 0.84, h * 0.8 * device.deviceAspect)
        case .watch:
            return min(w * 0.72, h * 0.72 * device.deviceAspect)
        case .mac:
            return min(w * 0.88, h * 0.8 * device.deviceAspect)
        }
    }

    @ViewBuilder
    private func titleBlock(width w: CGFloat) -> some View {
        VStack(spacing: w * 0.012) {
            if title.isEmpty == false {
                Text(title)
                    .font(.system(size: w * 0.072, weight: .bold, design: .rounded))
                    .foregroundStyle(background.titleColor)
                    .multilineTextAlignment(.center)
            }
            if subtitle.isEmpty == false {
                Text(subtitle)
                    .font(.system(size: w * 0.038, weight: .medium, design: .rounded))
                    .foregroundStyle(background.titleColor.opacity(0.75))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, w * 0.08)
    }
}

/// A device body drawn with shapes: bezel, screen, camera and buttons.
struct DeviceFrame: View {
    var device: DeviceKind
    var frameColor: FrameColor
    var screenshot: UIImage?

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                buttons(width: w, height: h)
                bodyShape(width: w, height: h)
            }
        }
    }

    @ViewBuilder
    private func bodyShape(width w: CGFloat, height h: CGFloat) -> some View {
        let corner = cornerRadius(width: w)
        let bezel = bezelWidth(width: w)
        ZStack {
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(frameColor.gradient)
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .stroke(Color.white.opacity(0.35), lineWidth: max(1, w * 0.003))
            screen(width: w, height: h, bezel: bezel, corner: corner)
        }
    }

    @ViewBuilder
    private func screen(width w: CGFloat, height h: CGFloat, bezel: CGFloat, corner: CGFloat) -> some View {
        let screenW = w - bezel * 2
        let screenH = h - bezel * 2
        let screenCorner = max(4, corner - bezel)
        ZStack {
            RoundedRectangle(cornerRadius: screenCorner, style: .continuous)
                .fill(Color.black)
            if let img = screenshot {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(width: screenW, height: screenH)
                    .clipped()
            } else {
                placeholder(width: screenW)
            }
            cameraMark(screenWidth: screenW, screenHeight: screenH)
        }
        .frame(width: screenW, height: screenH)
        .clipShape(RoundedRectangle(cornerRadius: screenCorner, style: .continuous))
    }

    @ViewBuilder
    private func placeholder(width w: CGFloat) -> some View {
        VStack(spacing: w * 0.03) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: w * 0.12))
                .foregroundStyle(Color.white.opacity(0.5))
            Text("导入截图")
                .font(.system(size: w * 0.05, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.5))
        }
    }

    @ViewBuilder
    private func cameraMark(screenWidth w: CGFloat, screenHeight h: CGFloat) -> some View {
        VStack {
            switch device {
            case .iPhone:
                Capsule()
                    .fill(Color.black)
                    .frame(width: w * 0.32, height: w * 0.085)
                    .padding(.top, w * 0.03)
            case .iPad, .mac:
                Circle()
                    .fill(Color.black.opacity(0.85))
                    .frame(width: w * 0.02, height: w * 0.02)
                    .padding(.top, w * 0.015)
            case .watch:
                EmptyView()
            }
            Spacer()
        }
    }

    @ViewBuilder
    private func buttons(width w: CGFloat, height h: CGFloat) -> some View {
        let bw = max(2, w * 0.012)
        ZStack {
            if device == .iPhone {
                // Left edge: action + volume keys
                RoundedRectangle(cornerRadius: bw / 2)
                    .fill(frameColor.gradient)
                    .frame(width: bw, height: h * 0.045)
                    .offset(x: -w / 2 - bw / 2 + 1, y: -h * 0.28)
                RoundedRectangle(cornerRadius: bw / 2)
                    .fill(frameColor.gradient)
                    .frame(width: bw, height: h * 0.085)
                    .offset(x: -w / 2 - bw / 2 + 1, y: -h * 0.18)
                RoundedRectangle(cornerRadius: bw / 2)
                    .fill(frameColor.gradient)
                    .frame(width: bw, height: h * 0.085)
                    .offset(x: -w / 2 - bw / 2 + 1, y: -h * 0.08)
                // Right edge: power key
                RoundedRectangle(cornerRadius: bw / 2)
                    .fill(frameColor.gradient)
                    .frame(width: bw, height: h * 0.12)
                    .offset(x: w / 2 + bw / 2 - 1, y: -h * 0.16)
            }
            if device == .watch {
                // Crown on the right edge
                RoundedRectangle(cornerRadius: bw)
                    .fill(frameColor.gradient)
                    .frame(width: w * 0.05, height: h * 0.09)
                    .offset(x: w / 2 + w * 0.02, y: -h * 0.12)
                RoundedRectangle(cornerRadius: bw)
                    .fill(frameColor.gradient)
                    .frame(width: w * 0.04, height: h * 0.16)
                    .offset(x: w / 2 + w * 0.015, y: h * 0.08)
            }
        }
    }

    private func cornerRadius(width w: CGFloat) -> CGFloat {
        switch device {
        case .iPhone: return w * 0.13
        case .iPad: return w * 0.05
        case .watch: return w * 0.24
        case .mac: return w * 0.025
        }
    }

    private func bezelWidth(width w: CGFloat) -> CGFloat {
        switch device {
        case .iPhone: return w * 0.028
        case .iPad: return w * 0.035
        case .watch: return w * 0.06
        case .mac: return w * 0.022
        }
    }
}
