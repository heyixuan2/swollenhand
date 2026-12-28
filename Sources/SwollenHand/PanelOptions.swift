import SwiftUI

/// What a slap opens, what it sounds like and where the Mac stands.
struct PanelOptions: View {
    @ObservedObject var model: PanelModel
    @ObservedObject var settings: ActionSettings
    @ObservedObject var sounds: SlapSounds

    var body: some View {
        VStack(spacing: 0) {
            OptionRow(name: say("Opens"), icon: "waveform", logo: settings.action.logo, value: settings.action.name) {
                actions
            }
            if settings.action.id == Action.custom.id { custom }
            line
            if settings.action.canSend {
                sendSwitch
                line
            }
            OptionRow(name: say("Sound"), icon: "speaker.wave.2", value: soundName) { soundChoices }
            if !sounds.problem.isEmpty { note(sounds.problem, .warning) }
            line
            OptionRow(name: say("Place"), icon: "table.furniture", value: model.place.name) { places }
        }
        .padding(.vertical, 4)
        .glassTile(radius: 24)
    }

    private var sendSwitch: some View {
        Toggle(isOn: $model.sends) {
            HStack(spacing: 10) {
                Image(systemName: "paperplane").font(.system(size: 13)).frame(width: 18)
                Text(say("Send when I stop")).font(.system(size: 13))
                Spacer(minLength: 0)
            }
        }
        .toggleStyle(RedSwitch())
        .padding(.horizontal, 14).frame(height: 36)
        .onChange(of: model.sends) { if model.sends { sounds.play(.send) } }
    }

    private var line: some View { Divider().padding(.leading, 42).padding(.trailing, 14) }

    private func note(_ text: String, _ colour: Color) -> some View {
        Text(text).font(.system(size: 11)).foregroundStyle(colour)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 42).padding(.trailing, 14).padding(.bottom, 8)
    }

    private var actions: some View {
        choice(say("Opens"), Binding(get: { settings.action.id }, set: { settings.choose($0) })) {
            ForEach(Action.presets) { item($0.label, $0.logo).tag($0.id) }
            item(say("Custom…"), Action.custom.logo).tag(Action.custom.id)
        }
    }

    private func item(_ name: String, _ logo: Image) -> some View {
        Label {
            Text(name)
        } icon: {
            logo
        }.labelStyle(.titleAndIcon)
    }

    private var soundName: String {
        sounds.choice == .custom ? sounds.ownName ?? sounds.choice.name : sounds.choice.name
    }

    @ViewBuilder private var soundChoices: some View {
        choice(say("Sound"), Binding(get: { sounds.choice }, set: { sounds.choose($0) })) {
            ForEach(SlapSound.builtIn) { Text($0.name).tag($0) }
            if let own = sounds.ownName { Text(own).tag(SlapSound.custom) }
            Text(SlapSound.off.name).tag(SlapSound.off)
        }
        Divider()
        Button(say("Your own start sound…")) { model.onChooseSound(.start) }
        Button(say("Your own end sound…")) { model.onChooseSound(.end) }
        Button(say("Your own send sound…")) { model.onChooseSound(.send) }
    }

    @ViewBuilder private var places: some View {
        choice(say("Place"), Binding(get: { model.place.name }, set: { model.choosePlace($0) })) {
            ForEach(model.places.all, id: \.name) { Text($0.name).tag($0.name) }
        }
        Divider()
        Button(say("Calibrate a new place…")) { model.onCalibrate("") }
    }

    private func choice<ID: Hashable>(
        _ name: String, _ value: Binding<ID>, @ViewBuilder _ all: () -> some View
    ) -> some View {
        Picker(name, selection: value, content: all).pickerStyle(.inline).labelsHidden()
    }

    @ViewBuilder private var custom: some View {
        HStack(spacing: 10) {
            Text(say("Shortcut")).font(.system(size: 13))
            Spacer()
            Button(recorderLabel) { (settings.recording, settings.refused) = (true, false) }
                .buttonStyle(.plain).font(.system(size: 13, weight: .medium))
                .padding(.horizontal, 10).frame(height: 24)
                .background(settings.recording ? Color.slap.opacity(0.25) : Color.chip, in: .capsule)
        }
        .padding(.leading, 42).padding(.trailing, 14).frame(height: 34)
        if settings.recording {
            note(
                settings.refused
                    ? say("It needs ⌘, ⌃ or ⌥, or it would type a letter.")
                    : say("Nothing happens? Another app is using those keys."),
                settings.refused ? .warning : .inkMuted)
        }
        OptionRow(name: say("Switch to"), icon: nil, value: appName) {
            choice(say("Switch to"), chosenApp) {
                Text(say("No app, just press")).tag("")
                ForEach(settings.apps(), id: \.id) {
                    item($0.name, AppLogo.image(of: $0.id) ?? Image(systemName: "app.dashed")).tag($0.id)
                }
            }
        }
    }

    private var recorderLabel: String {
        settings.recording ? say("Press the keys…") : settings.action.shortcut?.label ?? say("Click to record")
    }

    private var chosenApp: Binding<String> {
        Binding(get: { settings.action.app ?? "" }, set: { id in settings.set { $0.app = id.isEmpty ? nil : id } })
    }

    private var appName: String {
        guard let id = settings.action.app else { return say("No app, just press") }
        return settings.apps().first { $0.id == id }?.name ?? id
    }
}

/// One line of the panel: a name on the left, and what is chosen on the right, which opens the choices.
private struct OptionRow<Choices: View>: View {
    var name: String, icon: String?
    var logo: Image?
    var value: String
    @ViewBuilder var choices: () -> Choices

    var body: some View {
        HStack(spacing: 10) {
            if let icon { Image(systemName: icon).font(.system(size: 13)).frame(width: 18) }
            Text(name).font(.system(size: 13)).fixedSize()
            Spacer(minLength: 16)
            Menu(content: choices) {
                HStack(spacing: 5) {
                    logo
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
