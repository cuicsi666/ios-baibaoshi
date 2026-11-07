import SwiftUI

/// 浅色主题
enum RCTheme {
    static let bg = Color(hex: 0xF4F6F9)
    static let card = Color.white
    static let line = Color(hex: 0xE3E7EE)
    static let text = Color(hex: 0x111827)
    static let sub = Color(hex: 0x5B6577)
    static let dim = Color(hex: 0x98A2B3)
    static let accent = Color(hex: 0x0E9F6E)
    static let blue = Color(hex: 0x2563EB)
    static let orange = Color(hex: 0xE8830C)
    static let red = Color(hex: 0xE11D48)
    static let green = Color(hex: 0x0E9F6E)
    static let fill = Color(hex: 0xF0F3F7)
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: 1.0
        )
    }
}

struct RCCard<Content: View>: View {
    var content: () -> Content
    init(@ViewBuilder content: @escaping () -> Content) { self.content = content }
    var body: some View {
        // 液态玻璃卡片：材质模糊 + 高光描边 + 柔和双层阴影
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.ultraThinMaterial)
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [Color.white.opacity(0.8), Color.white.opacity(0.08),
                                                Color(hex: 0xDFE6F2).opacity(0.6)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 1)
            )
            .shadow(color: Color(hex: 0x1D3A6E).opacity(0.06), radius: 14, x: 0, y: 8)
            .shadow(color: Color.black.opacity(0.025), radius: 3, x: 0, y: 1)
    }
}

struct TagView: View {
    var text: String
    var color: Color = RCTheme.accent
    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(color.opacity(0.12))
            .foregroundColor(color)
            .clipShape(Capsule())
    }
}

struct SectionTitle: View {
    var text: String
    var icon: String? = nil
    var body: some View {
        HStack(spacing: 6) {
            if let i = icon {
                Image(systemName: i).font(.system(size: 12, weight: .semibold)).foregroundColor(RCTheme.accent)
            }
            Text(text).font(.system(size: 14, weight: .bold)).foregroundColor(RCTheme.text)
            Spacer()
        }
    }
}


struct PresetItem: Identifiable {
    var id: String
    var label: String
    var value: String
}


extension Notification.Name {
    static let rcForeground = Notification.Name("rc.foreground")
    /// V4.7：H.264 推流意外断开（ScreenView 监听后自动重启推流）
    static let rcH264Died = Notification.Name("rc.h264Died")
}
