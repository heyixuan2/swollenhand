import SwiftUI

final class Workout: ObservableObject {
    @Published var stats = Stats()
    var onFinish: () -> Void = {}
}

/// While this window is open, slaps only count and open nothing.
struct WorkoutView: View {
    @ObservedObject var model: Workout

    var body: some View {
        let today = model.stats.day()
        VStack(spacing: 16) {
            HStack(spacing: 24) {
                Hand(redness: min(Double(today.slaps) / 100, 1), beat: today.slaps)
                VStack(alignment: .leading, spacing: 6) {
                    Text("今天拍了 \(today.slaps) 下").font(.system(size: 28, weight: .bold)).monospacedDigit()
                    Text("约 \(today.kcal, specifier: "%.2f") 大卡").font(.title3).monospacedDigit()
                    Text(peanuts(today.kcal)).foregroundStyle(Color.inkMuted)
                }
                Spacer(minLength: 0)
            }
            week
            HStack {
                figure("连续", "\(model.stats.streak()) 天")
                figure("最多一天", "\(model.stats.best) 下")
                figure("一共", "\(model.stats.total) 下")
            }
            Spacer(minLength: 0)
            HStack {
                Text("这个窗口在最前面时随便拍，只计数，不会打开语音。\n卡路里是粗略估算，图个乐。手疼就停。")
                    .font(.caption).foregroundStyle(Color.inkMuted)
                Spacer()
                Button("完成") { model.onFinish() }.buttonStyle(.mainPill).keyboardShortcut(.defaultAction)
            }
        }
        .padding(28)
        .glassWindow()
    }

    private func peanuts(_ kcal: Double) -> String {
        let toNext = Stats.kcalPerPeanut - kcal.truncatingRemainder(dividingBy: Stats.kcalPerPeanut)
        let left = Int((toNext / Stats.kcalPerSlap).rounded(.up))
        let eaten = Int(kcal / Stats.kcalPerPeanut)
        return eaten == 0 ? "再拍 \(left) 下，抵一颗花生 🥜" : "抵了 \(eaten) 颗花生 🥜，再拍 \(left) 下抵下一颗"
    }

    private var week: some View {
        let days = model.stats.week()
        let most = max(days.map(\.slaps).max() ?? 0, 1)
        return HStack(alignment: .bottom, spacing: 12) {
            ForEach(Array(days.enumerated()), id: \.offset) { i, d in
                VStack(spacing: 4) {
                    Text(d.slaps > 0 ? "\(d.slaps)" : " ").font(.caption2).foregroundStyle(Color.inkMuted)
                        .monospacedDigit()
                    RoundedRectangle(cornerRadius: 4).fill(i == 6 ? Color.slap : Color.slap.opacity(0.35))
                        .frame(height: max(56 * Double(d.slaps) / Double(most), 3))
                    Text(i == 6 ? "今天" : d.label).font(.caption).foregroundStyle(Color.inkMuted)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 100, alignment: .bottom)
    }

    private func figure(_ name: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.headline).monospacedDigit()
            Text(name).font(.caption).foregroundStyle(Color.inkMuted)
        }
        .frame(maxWidth: .infinity)
    }
}
