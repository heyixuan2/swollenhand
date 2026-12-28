import SwiftUI

struct ActionSettingsView: View {
    @ObservedObject var model: ActionSettings
    @ObservedObject var sounds: SlapSounds

    var body: some View {
        VStack(spacing: 18) {
            Hand(redness: model.tries == 0 ? 0 : 0.6, beat: model.tries, size: 120)
            Text("拍一下，做什么").font(.system(size: 26, weight: .bold))
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 12) {
                GridRow {
                    Text("打开").foregroundStyle(Color.inkMuted)
                    actionPicker
                }
                GridRow {
                    Text("音效").foregroundStyle(Color.inkMuted)
                    SoundPicker(sounds: sounds)
                }
            }
            notes
            result
            Spacer(minLength: 0)
            Button("完成") { model.onFinish() }.buttonStyle(.mainPill).keyboardShortcut(.defaultAction)
        }
        .padding(28)
        .glassWindow()
    }

    private var actionPicker: some View {
        Picker("拍一下打开", selection: Binding(get: { model.action.id }, set: { model.choose($0) })) {
            ForEach(Action.presets) { Text($0.label).tag($0.id) }
            Divider()
            Text("自定义…").tag(Action.custom.id)
        }
        .labelsHidden().fixedSize()
    }

    @ViewBuilder private var notes: some View {
        if model.action.id == Action.follow.id {
            Text("在 ChatGPT、Claude、Antigravity 里就用它自己的听写，在别处切到 ChatGPT")
                .font(.caption).foregroundStyle(Color.inkMuted)
        }
        if model.action.id == Action.custom.id { custom }
        if !sounds.problem.isEmpty {
            Text(sounds.problem).font(.caption).foregroundStyle(Color.warning)
        } else if sounds.choice == .custom {
            Text("正在用 \(sounds.fileName ?? "")，最多放 \(Int(SlapSounds.longest)) 秒，免得被听写录进去")
                .font(.caption).foregroundStyle(Color.inkMuted).lineLimit(1).truncationMode(.middle)
        }
    }

    private var result: some View {
        VStack(spacing: 6) {
            if let g = model.lastTry {
                Text("✓ 拍了 \(force(g)) → \(model.action.label)").font(.headline).foregroundStyle(Color.good)
                Text("这里只是试拍。点「完成」或切到别的 App，再拍就会真的打开。").font(.callout).foregroundStyle(Color.inkMuted)
            } else {
                Text("拍一下试试，这里不会真的按键").font(.headline).foregroundStyle(Color.inkMuted)
            }
        }
    }

    private var recorderLabel: String {
        if model.recording { return "请按快捷键…" }
        return model.action.shortcut.map { "快捷键 \($0.label)" } ?? "点这里录快捷键"
    }

    private var chosenApp: Binding<String> {
        Binding(get: { model.action.app ?? "" }, set: { id in model.set { $0.app = id.isEmpty ? nil : id } })
    }

    private var custom: some View {
        VStack(spacing: 6) {
            HStack(spacing: 16) {
                Button(recorderLabel) { (model.recording, model.refused) = (true, false) }.buttonStyle(.pill)
                Picker("先切到", selection: chosenApp) {
                    Text("不切换，直接按").tag("")
                    ForEach(Self.apps(including: model.action.app), id: \.id) { Text($0.name).tag($0.id) }
                }
                .frame(width: 260)
            }
            if model.recording {
                Text(model.refused ? "要带上 ⌘、⌃ 或 ⌥，不然会变成打字" : "按 Esc 取消。按了没反应，说明这个键被别的 App 占用了。")
                    .font(.caption).foregroundStyle(model.refused ? Color.warning : Color.inkMuted)
            }
        }
    }

    /// Apps that are open now, plus the chosen one even if it is not.
    static func apps(including chosen: String?) -> [(id: String, name: String)] {
        var all = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }
            .compactMap { a in a.bundleIdentifier.map { (id: $0, name: a.localizedName ?? $0) } }
        if let c = chosen, !all.contains(where: { $0.id == c }) {
            let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: c)
            all.append((c, url?.deletingPathExtension().lastPathComponent ?? c))
        }
        return all.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
    }
}

/// Choosing a sound plays it.
private struct SoundPicker: View {
    @ObservedObject var sounds: SlapSounds
    @State private var choosingFile = false

    var body: some View {
        Picker("音效", selection: Binding(get: { sounds.choice.id }, set: pick)) {
            ForEach(SlapSound.builtIn) { Text($0.name).tag($0.id) }
            Divider()
            if sounds.fileName != nil { Text(SlapSound.custom.name).tag(SlapSound.custom.id) }
            Text("选一个声音文件…").tag("file")
            Divider()
            Text(SlapSound.off.name).tag(SlapSound.off.id)
        }
        .labelsHidden().fixedSize()
        .fileImporter(isPresented: $choosingFile, allowedContentTypes: [.audio]) { result in
            if case .success(let file) = result { sounds.use(file) }
        }
    }

    private func pick(_ id: String) {
        if let sound = SlapSound(rawValue: id) { sounds.choose(sound) } else { choosingFile = true }
    }
}
