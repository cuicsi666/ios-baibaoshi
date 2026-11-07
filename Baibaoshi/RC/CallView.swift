import SwiftUI

// MARK: - 通话视图（双向语音）

struct CallView: View {
    @State private var active = false
    @State private var elapsed = 0
    @State private var timer: Timer?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            LiquidBackground()
            VStack(spacing: 30) {
                Spacer()

                // 通话状态图标
                ZStack {
                    Circle()
                        .fill(active ? Color.green.opacity(0.15) : Color.red.opacity(0.15))
                        .frame(width: 120, height: 120)
                    Image(systemName: active ? "phone.fill" : "phone.down.fill")
                        .font(.system(size: 48))
                        .foregroundColor(active ? .green : .red)
                        .scaleEffect(active ? 1.0 : 0.8)
                        .animation(.easeInOut(duration: 0.3), value: active)
                }

                VStack(spacing: 8) {
                    Text(active ? "通话中" : "通话已结束")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    if active {
                        Text(timeString(elapsed))
                            .font(.system(size: 18, design: .monospaced))
                            .foregroundColor(.secondary)
                    } else {
                        Text("点击下方按钮开始通话")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                // 底部按钮
                Button {
                    toggleCall()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: active ? "phone.down.fill" : "phone.fill")
                            .font(.system(size: 20, weight: .semibold))
                        Text(active ? "结束通话" : "开始通话")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        Capsule()
                            .fill(active ? Color.red : Color.green)
                            .shadow(color: (active ? Color.red : Color.green).opacity(0.35), radius: 12, y: 6)
                    )
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .navigationBarHidden(true)
        .onDisappear {
            if active { stopCall() }
        }
    }

    private func toggleCall() {
        if active {
            stopCall()
        } else {
            startCall()
        }
    }

    private func startCall() {
        Task {
            do {
                try await Agent.shared.callStart()
                active = true
                elapsed = 0
                timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                    elapsed += 1
                }
            } catch {
                print("startCall error: \(error)")
            }
        }
    }

    private func stopCall() {
        Task {
            do {
                try await Agent.shared.callStop()
                active = false
                timer?.invalidate()
                timer = nil
            } catch {
                print("stopCall error: \(error)")
            }
        }
    }

    private func timeString(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

// MARK: - 摄像头视图

struct CameraView: View {
    @State private var active = false
    @State private var facing = "back"
    @State private var image: UIImage?
    @State private var timer: Timer?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    Text(active ? "正在加载画面…" : "点击下方按钮开启摄像头")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                }
            }

            VStack {
                Spacer()
                HStack(spacing: 20) {
                    // 切换摄像头
                    Button {
                        switchCamera()
                    } label: {
                        Image(systemName: "arrow.triangle.2.circlepath.camera")
                            .font(.system(size: 22))
                            .foregroundColor(.white)
                            .frame(width: 50, height: 50)
                            .background(Circle().fill(Color.black.opacity(0.5)))
                    }

                    // 开关
                    Button {
                        toggleCamera()
                    } label: {
                        Image(systemName: active ? "stop.fill" : "play.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                            .frame(width: 64, height: 64)
                            .background(Circle().fill(active ? Color.red : Color.green))
                    }

                    // 关闭
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 22))
                            .foregroundColor(.white)
                            .frame(width: 50, height: 50)
                            .background(Circle().fill(Color.black.opacity(0.5)))
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
        .onDisappear {
            if active { stopCamera() }
        }
    }

    private func toggleCamera() {
        if active {
            stopCamera()
        } else {
            startCamera()
        }
    }

    private func startCamera() {
        Task {
            do {
                try await Agent.shared.cameraStart(facing: facing)
                active = true
                startStreaming()
            } catch {
                print("startCamera error: \(error)")
            }
        }
    }

    private func stopCamera() {
        Task {
            do {
                try await Agent.shared.cameraStop()
                active = false
                timer?.invalidate()
                timer = nil
                image = nil
            } catch {
                print("stopCamera error: \(error)")
            }
        }
    }

    private func switchCamera() {
        Task {
            do {
                let newFacing = try await Agent.shared.cameraSwitch()
                facing = newFacing
            } catch {
                print("switchCamera error: \(error)")
            }
        }
    }

    private func startStreaming() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            Task {
                do {
                    let data = try await Agent.shared.cameraFrame()
                    if let img = UIImage(data: data) {
                        image = img
                    }
                } catch {
                    // 忽略单帧错误
                }
            }
        }
    }
}
