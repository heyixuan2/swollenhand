import SwiftUI

/// What a slap opens, what it sounds like and where the Mac stands.
struct PanelOptions: View {
    @ObservedObject var model: PanelModel
    @ObservedObject var settings: ActionSettings
    @ObservedObject var sounds: SlapSounds

    var body: some View {
        VStack(spacing: 0) {
            OptionRow(name: "打开", icon: "waveform", value: settings.action.name) { actions }
            if settings.action.id == Action.custom.id { custom }
            line
            OptionRow(name: "音效", icon: "speaker.wave.2", value: soundName) { soundChoices }
            if !sounds.problem.isEmpty { note(sounds.problem, .warning) }
            line
            OptionRow(name: "地方", icon: "table.furniture", value: model.place.name) { places }
        }
        .padding(.vertical, 4)
        .glassTile(radius: 24)
    }

    private var line: some View { Divider().padding(.leading, 42).padding(.trailing, 14) }

    private func note(_ text: String, _ colour: Color) -> some View {
        Text(text).font(.system(size: 11)).foregroundStyle(colour)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 42).padding(.trailing, 14).padding(.bottom, 8)
    }

    private var actions: some View {
        choice("打开", Binding(get: { settings.action.id }, set: { settings.choose($0) })) {
            ForEach(Action.presets) { Text($0.label).tag($0.id) }
            Text("自定义…").tag(Action.custom.id)
        }
    }

    private var soundName: String {
        sounds.choice == .custom ? sounds.fileName ?? sounds.choice.name : sounds.choice.name
    }

    @ViewBuilder private var soundChoices: some View {
        choice("音效", Binding(get: { sounds.choice }, set: { sounds.choose($0) })) {
            ForEach(SlapSound.builtIn) { Text($0.name).tag($0) }
            if let file = sounds.fileName { Text(file).tag(SlapSound.custom) }
            Text(SlapSound.off.name).tag(SlapSound.off)
        }
        Divider()
        Button("选一个声音文件…") { model.onChooseSound() }
    }

    @ViewBuilder private var places: some View {
        choice("地方", Binding(get: { model.place.name }, set: { model.choosePlace($0) })) {
            ForEach(model.places.all, id: \.name) { Text($0.name).tag($0.name) }
        }
        Divider()
        Button("校准新地方…") { model.onCalibrate("") }
    }

    private func choice<ID: Hashable>(
        _ name: String, _ value: Binding<ID>, @ViewBuilder _ all: () -> some View
    ) -> some View {
        Picker(name, selection: value, content: all).pickerStyle(.inline).labelsHidden()
    }

    @ViewBuilder private var custom: some View {
        HStack(spacing: 10) {
            Text("快捷键").font(.system(size: 13))
            Spacer()
            Button(recorderLabel) { (settings.recording, settings.refused) = (true, false) }
                .buttonStyle(.plain).font(.system(size: 13, weight: .medium))
                .padding(.horizontal, 10).frame(height: 24)
                .background(settings.recording ? Color.slap.opacity(0.25) : Color.chip, in: .capsule)
        }
        .padding(.leading, 42).padding(.trailing, 14).frame(height: 34)
        if settings.recording {
            note(
                settings.refused ? "要带上 ⌘、⌃ 或 ⌥，不然会变成打字" : "按了没反应，就是被别的 App 占用了。",
                settings.refused ? .warning : .inkMuted)
        }
        OptionRow(name: "先切到", icon: nil, value: appName) {
            choice("先切到", chosenApp) {
                Text("不切换，直接按").tag("")
                ForEach(settings.apps(), id: \.id) { Text($0.name).tag($0.id) }
            }
        }
    }

    private var recorderLabel: String {
        settings.recording ? "请按快捷键…" : settings.action.shortcut?.label ?? "点这里录"
    }

    private var chosenApp: Binding<String> {
        Binding(get: { settings.action.app ?? "" }, set: { id in settings.set { $0.app = id.isEmpty ? nil : id } })
    }

    private var appName: String {
        guard let id = settings.action.app else { return "不切换，直接按" }
        return settings.apps().first { $0.id == id }?.name ?? id
    }
}

/// One line of the panel: a name on the left, and what is chosen on the right, which opens the choices.
private struct OptionRow<Choices: View>: View {
    var name: String, icon: String?, value: String
    @ViewBuilder var choices: () -> Choices

    var body: some View {
        HStack(spacing: 10) {
            if let icon { Image(systemName: icon).font(.system(size: 13)).frame(width: 18) }
            Text(name).font(.system(size: 13)).fixedSize()
            Spacer(minLength: 16)
            Menu(content: choices) {
                HStack(spacing: 5) {
                    Text(value).font(.system(size: 13, weight: .medium)).lineLimit(1).truncationMode(.middle)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 9, weight: .semibold))
                }
                .frame(height: 36).contentShape(Rectangle())
            }
            .menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden)
            .accessibilityLabel(name).accessibilityValue(value)
        }
        .padding(.leading, icon == nil ? 42 : 14).padding(.trailing, 14).frame(height: 36)
    }
}
