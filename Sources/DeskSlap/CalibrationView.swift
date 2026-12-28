import SwiftUI

struct CalibrationView: View {
    @ObservedObject var model: Calibration

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch model.step {
                case .intro: intro
                case .typing: typing
                case .slapping: slapping
                case .adjust: AdjustView(model: model)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            Text(model.hint).font(.callout).foregroundStyle(Color.warning).frame(height: 20)
        }
        .padding(28)
        .glassWindow()
    }

    private var intro: some View {
        VStack(spacing: 20) {
            Hand()
            PageTitle("先认识一下你的手劲", "每个人的力气和桌子都不一样，花 20 秒校准一次。\n先用力敲键盘 10 秒，再拍 5 下桌子。")
            TextField("这是哪里？比如：家里的木桌", text: $model.name)
                .textFieldStyle(.plain).multilineTextAlignment(.center)
                .padding(.vertical, 8).frame(width: 260)
                .background(Color.chip, in: .capsule)
            Button("开始") { model.startTyping() }.buttonStyle(.mainPill).keyboardShortcut(.defaultAction)
        }
    }

    private var typing: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle().stroke(Color.chip, lineWidth: 10)
                Circle().trim(from: 0, to: model.progress)
                    .stroke(Color.brand, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(Int((Calibration.typingTime * (1 - model.progress)).rounded(.up)))")
                    .font(.system(size: 54, weight: .bold, design: .rounded)).monospacedDigit()
            }
            .frame(width: 140, height: 140)
            PageTitle("用力敲键盘", model.keys == 0 ? "随便敲，一开始敲就计时" : "继续，别停")
            Text("已敲 \(model.keys) 下，最重 \(force(model.typing)) · 不记录你敲了什么")
                .font(.callout).foregroundStyle(Color.inkMuted).monospacedDigit()
        }
    }

    private var slapping: some View {
        let done = model.slaps.count
        let needed = Calibration.slapsNeeded
        return VStack(spacing: 24) {
            Hand(redness: Double(done) / Double(needed), beat: done)
            PageTitle("拍 5 下桌子", "用你平时顺手的力气，一下一下拍，不用使劲。\n拍桌面，别拍电脑。")
            HStack(spacing: 12) {
                ForEach(0..<needed, id: \.self) { i in
                    Circle().fill(i < done ? Color.slap : Color.chip).frame(width: 14, height: 14)
                }
            }
            .accessibilityElement().accessibilityLabel("已拍 \(done) 下，共 \(needed) 下")
        }
    }
}

struct PageTitle: View {
    var title: String, detail: String

    init(_ title: String, _ detail: String) { (self.title, self.detail) = (title, detail) }

    var body: some View {
        VStack(spacing: 8) {
            Text(title).font(.system(size: 26, weight: .bold))
            Text(detail).foregroundStyle(Color.inkMuted).multilineTextAlignment(.center)
        }
    }
}

/// The slider page: how hard counts as a slap.
private struct AdjustView: View {
    @ObservedObject var model: Calibration

    var body: some View {
        VStack(spacing: 18) {
            PageTitle(
                "多重才算拍", model.slaps.isEmpty ? "左右拖动红线，再拍一下试试" : "推荐值 \(force(model.recommended))。不顺手就拖动红线。")
            ForceSlider(line: $model.line, typing: model.typing, slaps: model.slaps, lastTry: model.lastTry)
            VStack(spacing: 6) {
                if !model.slaps.isEmpty {
                    Text("校准时的 \(model.slaps.count) 下，会识别到 \(model.caught) 下")
                        .foregroundStyle(model.caught == model.slaps.count ? Color.inkMuted : Color.warning)
                }
                if model.line <= model.typing {
                    Text("红线比你打字最重的一下还轻，容易误触发").foregroundStyle(Color.warning)
                }
                lastTry.monospacedDigit().font(.headline)
            }
            buttons
        }
    }

    private var lastTry: Text {
        switch model.lastTry {
        case .slap(let g)? where g >= model.line: Text("✓ 刚才拍了 \(force(g))，会触发").foregroundStyle(Color.good)
        case .slap(let g)?: Text("✗ 刚才拍了 \(force(g))，太轻，不会触发").foregroundStyle(Color.inkMuted)
        case .key(let g)? where g >= model.line:
            Text("刚才敲字 \(force(g))，过了红线，建议往右调").foregroundStyle(Color.warning)
        case .key(let g)?: Text("刚才敲字 \(force(g))，不会触发").foregroundStyle(Color.inkMuted)
        case nil: Text("拍一下，或者敲几个字试试，这里不会真的打开语音").foregroundStyle(Color.inkMuted)
        }
    }

    private var buttons: some View {
        HStack {
            Button("重新校准") { model.begin(suggestedName: model.name) }.buttonStyle(.pill)
            if !model.slaps.isEmpty {
                Button("恢复推荐值") { model.line = model.recommended }.buttonStyle(.pill)
                    .disabled(abs(model.line - model.recommended) < 0.001)
            }
            Spacer()
            Button("完成") { model.finish() }.buttonStyle(.mainPill).keyboardShortcut(.defaultAction)
        }
    }
}
