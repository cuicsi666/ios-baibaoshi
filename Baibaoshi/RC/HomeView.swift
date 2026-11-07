import SwiftUI

/// V6.0 新首页：液态玻璃 + 动态卡片 + 任务快捷栏
struct HomeView: View {
    @EnvironmentObject var app: AppState
    @ObservedObject var store: TaskStore
    @State private var showSettings = false
    @State private var stats: LiveStats?
    @State private var runTask: AutoTask? = nil
    @State private var pulse = false

    var body: some View {
        ZStack {
            LiquidBackground()
            ScrollView {
                VStack(spacing: 16) {
                    header
                    heroCard
                    metricsRow
                    tasksCard
                    quickActions
                    footer
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text("小龙虾 · 远程控制")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(hex: 0x5B6577))
                Text(app.deviceInfo?.model ?? "连接中…")
                    .font(.system(size: 25, weight: .bold))
                    .foregroundColor(Color(hex: 0x0F172A))
            }
            Spacer()
            Button {
                showSettings = true
            } label: {
                ZStack {
                    Circle().fill(.ultraThinMaterial)
                        .frame(width: 38, height: 38)
                    Circle().strokeBorder(Color.white.opacity(0.7), lineWidth: 1)
                        .frame(width: 38, height: 38)
                    Image(systemName: "gearshape")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: 0x334155))
                }
            }
            .pressable()
        }
    }

    private var heroCard: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(app.lastError == nil ? "已连接" : "未连接")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(app.lastError == nil ? Color(hex: 0x059669) : Color(hex: 0xB91C1C))
                Text(app.deviceInfo?.android ?? "")
                    .font(.system(size: 11))
                    .foregroundColor(Color(hex: 0x5B6577))
                Text(app.baseURL)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(Color(hex: 0x94A3B8))
            }
            Spacer()
            // 在线状态：渐变球 + 呼吸光
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Color(hex: 0x34D399).opacity(0.25), .clear],
                                         center: .center, startRadius: 6, endRadius: 40))
                    .frame(width: 68, height: 68)
                    .scaleEffect(pulse ? 1.15 : 0.9)
                    .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: pulse)
                Circle()
                    .fill(LinearGradient(colors: [Color(hex: 0x34D399), Color(hex: 0x059669)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 32, height: 32)
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.6), lineWidth: 2))
            }
        }
        .glassCard()
        .onAppear { pulse = true }
        .task {
            while !Task.isCancelled {
                stats = try? await Agent.shared.stats()
                try? await Task.sleep(nanoseconds: 6_000_000_000)
            }
        }
    }

    private var metricsRow: some View {
        let b = stats?.battery
        let cpu = stats?.cpu?.usage ?? 0
        let mem = stats?.mem?.used_pct ?? 0
        let lvl = b?.level ?? 0
        let temp = b?.temperature_c ?? 0
        let charging = b?.status == 2 || b?.status == 5
        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            metric(icon: charging ? "battery.100.bolt" : "battery.100",
                   title: charging ? "充电中" : "电量",
                   value: "\(lvl)%", color: Color(hex: 0x059669))
            metric(icon: "thermometer.medium", title: "电池温度",
                   value: String(format: "%.1f°C", temp),
                   color: temp > 40 ? Color(hex: 0xDC2626) : Color(hex: 0x0891B2))
            metric(icon: "cpu", title: "CPU 负载",
                   value: String(format: "%.0f%%", cpu), color: Color(hex: 0x6366F1))
            metric(icon: "memorychip", title: "内存占用",
                   value: String(format: "%.0f%%", mem), color: Color(hex: 0xDB2777))
        }
    }

    private func metric(icon: String, title: String, value: String, color: Color) -> some View {
        HStack(spacing: 10) {
            GlassCircleIcon(systemName: icon, tint: color)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 10)).foregroundColor(Color(hex: 0x94A3B8))
                AnimatedNumber(text: value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: 0x0F172A))
                    .animation(.easeInOut(duration: 0.3), value: value)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(GlassMaterial(cornerRadius: 16))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
            .strokeBorder(Color.white.opacity(0.6), lineWidth: 1))
        .shadow(color: Color(hex: 0x1D3A6E).opacity(0.05), radius: 8, x: 0, y: 4)
    }

    private var tasksCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("自动化任务", systemImage: "play.circle.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(hex: 0x334155))
                Spacer()
                Text("\(store.tasks.count) 个")
                    .font(.system(size: 11))
                    .foregroundColor(Color(hex: 0x94A3B8))
            }
            if store.tasks.isEmpty {
                Text("还没有任务，在「工具 → 自动化任务」里创建")
                    .font(.system(size: 11))
                    .foregroundColor(Color(hex: 0x94A3B8))
            } else {
                ForEach(store.tasks.prefix(3)) { t in
                    Button {
                        store.run(t)
                    } label: {
                        HStack(spacing: 10) {
                            GlassCircleIcon(systemName: t.hasSchedule ? "clock.fill" : "play.fill",
                                            tint: t.hasSchedule ? Color(hex: 0xF59E0B) : Color(hex: 0x2563EB))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(t.name)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(Color(hex: 0x0F172A))
                                Text(t.hasSchedule ? "定时 \(t.time)" : "手动运行")
                                    .font(.system(size: 10))
                                    .foregroundColor(Color(hex: 0x94A3B8))
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(Color(hex: 0xCBD5E1))
                        }
                        .padding(10)
                        .background(Color.white.opacity(0.55))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .pressable()
                }
            }
        }
        .glassCard()
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("快捷操作")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color(hex: 0x334155))
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()),
                                GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                qa("homepod", "主页") { try await Agent.shared.key("home") }
                qa("square.on.square", "多任务") { try await Agent.shared.key("recents") }
                qa("chevron.left", "返回") { try await Agent.shared.key("back") }
                qa("power", "电源") { try await Agent.shared.key("power") }
                qa("speaker.wave.2", "音量+") { try await Agent.shared.key("volume_up") }
                qa("speaker.slash", "音量-") { try await Agent.shared.key("volume_down") }
                qa("sun.max", "唤醒") { try await Agent.shared.key("wake") }
                qa("lock", "锁屏") { try await Agent.shared.key("sleep") }
            }
        }
        .glassCard()
    }

    private func qa(_ icon: String, _ label: String, action: @escaping () async throws -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            Task { try? await action() }
        } label: {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                Text(label).font(.system(size: 10))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.55))
            .foregroundColor(Color(hex: 0x334155))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .pressable()
    }

    private var footer: some View {
        Text("V6.0 · 液态玻璃 UI")
            .font(.system(size: 10))
            .foregroundColor(Color(hex: 0xCBD5E1))
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }
}
