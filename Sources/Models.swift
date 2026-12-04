import SwiftUI

enum DeviceKind: String, CaseIterable, Identifiable {
    case iPhone = "iPhone"
    case iPad = "iPad"
    case watch = "Watch"
    case mac = "Mac"

    var id: String { rawValue }

    /// App Store Connect pixel size for this device class.
    var exportPixelSize: CGSize {
        switch self {
        case .iPhone: return CGSize(width: 1320, height: 2868)
        case .iPad: return CGSize(width: 2064, height: 2752)
        case .watch: return CGSize(width: 416, height: 496)
        case .mac: return CGSize(width: 2880, height: 1800)
        }
    }

    var renderScale: CGFloat {
        switch self {
        case .iPhone: return 3
        case .iPad: return 2
        case .watch: return 2
        case .mac: return 2
        }
    }

    var canvasPointSize: CGSize {
        CGSize(width: exportPixelSize.width / renderScale,
               height: exportPixelSize.height / renderScale)
    }

    /// Width-to-height ratio of the device body.
    var deviceAspect: CGFloat {
        switch self {
        case .iPhone: return 0.49
        case .iPad: return 0.72
        case .watch: return 0.82
        case .mac: return 1.52
        }
    }

    var exportLabel: String {
        switch self {
        case .iPhone: return "iPhone 6.9 英寸 · 1320×2868"
        case .iPad: return "iPad 13 英寸 · 2064×2752"
        case .watch: return "Apple Watch · 416×496"
        case .mac: return "Mac · 2880×1800"
        }
    }
}

enum FrameColor: String, CaseIterable, Identifiable {
    case titanium = "原色钛"
    case black = "黑色"
    case white = "白色"
    case blue = "蓝色"
    case desert = "沙漠色"

    var id: String { rawValue }

    var gradient: LinearGradient {
        switch self {
        case .titanium:
            return LinearGradient(colors: [Color(white: 0.78), Color(white: 0.55), Color(white: 0.72)],
                                  startPoint: .topLeading, endPoint: .bottomTrailing)
        case .black:
            return LinearGradient(colors: [Color(white: 0.22), Color(white: 0.05), Color(white: 0.16)],
                                  startPoint: .topLeading, endPoint: .bottomTrailing)
        case .white:
            return LinearGradient(colors: [Color(white: 0.98), Color(white: 0.82), Color(white: 0.94)],
                                  startPoint: .topLeading, endPoint: .bottomTrailing)
        case .blue:
            return LinearGradient(colors: [Color(red: 0.35, green: 0.48, blue: 0.72),
                                           Color(red: 0.16, green: 0.24, blue: 0.44),
                                           Color(red: 0.28, green: 0.4, blue: 0.64)],
                                  startPoint: .topLeading, endPoint: .bottomTrailing)
        case .desert:
            return LinearGradient(colors: [Color(red: 0.82, green: 0.7, blue: 0.55),
                                           Color(red: 0.62, green: 0.5, blue: 0.36),
                                           Color(red: 0.76, green: 0.64, blue: 0.5)],
                                  startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}

enum BackgroundStyle: String, CaseIterable, Identifiable {
    case ocean = "深海蓝"
    case sunset = "晚霞"
    case mint = "薄荷"
    case graphite = "石墨"
    case pearl = "珍珠白"
    case violet = "紫罗兰"

    var id: String { rawValue }

    var gradient: LinearGradient {
        switch self {
        case .ocean:
            return LinearGradient(colors: [Color(red: 0.05, green: 0.18, blue: 0.38),
                                           Color(red: 0.1, green: 0.42, blue: 0.72)],
                                  startPoint: .top, endPoint: .bottom)
        case .sunset:
            return LinearGradient(colors: [Color(red: 0.98, green: 0.55, blue: 0.35),
                                           Color(red: 0.85, green: 0.25, blue: 0.45)],
                                  startPoint: .top, endPoint: .bottom)
        case .mint:
            return LinearGradient(colors: [Color(red: 0.55, green: 0.9, blue: 0.78),
                                           Color(red: 0.2, green: 0.68, blue: 0.6)],
                                  startPoint: .top, endPoint: .bottom)
        case .graphite:
            return LinearGradient(colors: [Color(white: 0.28), Color(white: 0.08)],
                                  startPoint: .top, endPoint: .bottom)
        case .pearl:
            return LinearGradient(colors: [Color(white: 0.99), Color(white: 0.88)],
                                  startPoint: .top, endPoint: .bottom)
        case .violet:
            return LinearGradient(colors: [Color(red: 0.45, green: 0.3, blue: 0.85),
                                           Color(red: 0.25, green: 0.15, blue: 0.55)],
                                  startPoint: .top, endPoint: .bottom)
        }
    }

    var titleColor: Color {
        switch self {
        case .pearl, .mint: return Color.black.opacity(0.85)
        default: return Color.white
        }
    }
}

enum LayoutStyle: String, CaseIterable, Identifiable {
    case titleTop = "标题在上"
    case titleBottom = "标题在下"
    case deviceOnly = "纯设备"

    var id: String { rawValue }
}
