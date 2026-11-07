import SwiftUI

// MARK: - iOS 27 风格液态玻璃组件
// 实现策略：iOS 18+ 用系统 Liquid Glass API；旧版本用 .ultraThinMaterial 拟合（同样是高斯模糊+高光描边）

struct LiquidBackground: View {
    var body: some View {
        ZStack {
            Color.white
            RadialGradient(colors: [Color(hex: 0xCFE4FF), Color(hex: 0xF5F7FB)],
                           center: .topLeading, startRadius: 0, endRadius: 700)
            RadialGradient(colors: [Color(hex: 0xE9F5EF), .clear],
                           center: .bottomTrailing, startRadius: 0, endRadius: 700)
            RadialGradient(colors: [Color(hex: 0xF4E9FF).opacity(0.8), .clear],
                           center: .topTrailing, startRadius: 0, endRadius: 500)
        }
        .ignoresSafeArea()
    }
}

extension View {
    /// 液态玻璃卡片（圆角、高光描边、阴影、按压回弹）
    func glassCard(cornerRadius: CGFloat = 22, intensity: Double = 1) -> some View {
        self
            .padding(16)
            .background(GlassMaterial(cornerRadius: cornerRadius, intensity: intensity))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [Color.white.opacity(0.75), Color.white.opacity(0.05),
                                                Color(hex: 0xDFE6F2).opacity(0.7)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 1)
            )
            .shadow(color: Color(hex: 0x1D3A6E).opacity(0.06), radius: 18, x: 0, y: 10)
            .shadow(color: Color.black.opacity(0.025), radius: 3, x: 0, y: 1)
    }

    func glassPill() -> some View {
        self
            .padding(.horizontal, 12).padding(.vertical, 7)
            .background(Capsule().fill(Color.white.opacity(0.45)))
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.6), lineWidth: 0.8))
    }

    func spring() -> some View {
        self.animation(.spring(response: 0.36, dampingFraction: 0.78, blendDuration: 0), value: UUID())
    }
}

struct GlassMaterial: View {
    var cornerRadius: CGFloat = 22
    var intensity: Double = 1
    var body: some View {
        if #available(iOS 18.0, *) {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(.ultraThinMaterial)
                .opacity(intensity)
        } else {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Color.white.opacity(0.65 * intensity))
        }
    }
}

/// 按压缩放（液态玻璃按钮手感）
struct Pressable: ViewModifier {
    @GestureState private var pressed = false
    func body(content: Content) -> some View {
        content
            .scaleEffect(pressed ? 0.965 : 1)
            .animation(.spring(response: 0.24, dampingFraction: 0.68), value: pressed)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .updating($pressed) { _, s, _ in s = true }
            )
    }
}

extension View {
    func pressable() -> some View { modifier(Pressable()) }
}

/// 数字变化时滚动动画（电量/温度）
struct AnimatedNumber: View {
    var text: String
    var body: some View {
        Text(text)
            .contentTransition(.numericText())
    }
}

/// 胶囊形液态 TabBar（悬浮）
struct GlassTabBar: View {
    @Binding var selection: Int
    let items: [(String, String)]  // (图标, 标题)

    var body: some View {
        HStack(spacing: 2) {
            ForEach(Array(items.enumerated()), id: \.offset) { i, it in
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.74)) { selection = i }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: it.0)
                            .font(.system(size: 17, weight: .semibold))
                        Text(it.1).font(.system(size: 10, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        Group {
                            if selection == i {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color.white.opacity(0.85))
                                    .shadow(color: Color(hex: 0x2563EB).opacity(0.12), radius: 6, x: 0, y: 3)
                            }
                        }
                    )
                    .foregroundColor(selection == i ? Color(hex: 0x2563EB) : Color(hex: 0x6B7280))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(Color.white.opacity(0.6), lineWidth: 1)
        )
        .shadow(color: Color(hex: 0x1D3A6E).opacity(0.10), radius: 20, x: 0, y: 8)
        .padding(.horizontal, 14)
        .padding(.bottom, 14)
    }
}

/// 液态圆形图标
struct GlassCircleIcon: View {
    var systemName: String
    var tint: Color = .blue
    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [tint.opacity(0.85), tint], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 40, height: 40)
                .overlay(Circle().strokeBorder(Color.white.opacity(0.5), lineWidth: 1))
            Image(systemName: systemName)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}
