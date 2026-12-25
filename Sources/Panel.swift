import SwiftUI

@MainActor
private enum DictionaryFile {
    static let words: [Substring] = {
        guard let url = Bundle.main.url(forResource: "words", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return text.split(separator: "\n")
    }()
}

struct Options: View {
    @Binding var length: Int
    @Binding var numbers: Bool
    @Binding var symbols: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Text("Longitud")
                Slider(value: Binding(get: { Double(length) }, set: { length = Int($0.rounded()) }),
                       in: 5...64) { Text("Longitud") }.labelsHidden()
                Stepper(value: $length, in: Generator.lengths) {
                    Text(length.formatted()).monospacedDigit().frame(width: 24)
                }
            }
            HStack(spacing: 24) {
                Toggle("Números", isOn: $numbers)
                Toggle("Símbolos", isOn: $symbols)
            }
        }
    }
}

struct SettingsView: View {
    @AppStorage("quickLength") private var length = 16
    @AppStorage("quickNumbers") private var numbers = true
    @AppStorage("quickSymbols") private var symbols = true
    @AppStorage("rememberLength") private var rememberLength = true
    @AppStorage("rememberOptions") private var rememberOptions = false
    @AppStorage("rememberPattern") private var rememberPattern = true
    @AppStorage("closeOnCopy") private var closeOnCopy = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Copia rápida", systemImage: "bolt.fill").font(.headline)
            Text("Opciones de Copy Random Password en Tinycast.")
                .font(.callout).foregroundStyle(.secondary)
            Options(length: $length, numbers: $numbers, symbols: $symbols)
            Divider()
            Text("Al generar").font(.headline)
            Toggle("Cerrar al copiar", isOn: $closeOnCopy)
            Toggle("Recordar la longitud", isOn: $rememberLength)
            Toggle("Recordar números y símbolos", isOn: $rememberOptions)
            Toggle("Recordar el formato personalizado", isOn: $rememberPattern)
        }
        .onChange(of: rememberLength) { _, keep in
            if !keep { Preferences.shared.removeObject(forKey: "length") }
        }
        .onChange(of: rememberOptions) { _, keep in
            if !keep {
                Preferences.shared.removeObject(forKey: "numbers")
                Preferences.shared.removeObject(forKey: "symbols")
            }
        }
        .onChange(of: rememberPattern) { _, keep in
            if !keep { Preferences.shared.removeObject(forKey: "pattern") }
        }
        .padding(20).frame(width: 368)
    }
}

struct Panel: View {
    @AppStorage("rememberLength") private var rememberLength = true
    @AppStorage("rememberOptions") private var rememberOptions = false
    @AppStorage("rememberPattern") private var rememberPattern = true
    @AppStorage("closeOnCopy") private var closeOnCopy = false
    @State private var memorable: Bool
    @State private var length: Int
    @State private var numbers: Bool
    @State private var symbols: Bool
    @State private var pattern: String
    @State private var secret = ""
    @State private var failure: String?
    @State private var visible = false
    @State private var copied = false
    @State private var settings = false

    init(memorable: Bool) {
        let prefs = Preferences.shared
        _memorable = State(initialValue: memorable)
        _length = State(initialValue: Preferences.length("length", in: prefs))
        _numbers = State(initialValue: prefs.object(forKey: "numbers") as? Bool ?? true)
        _symbols = State(initialValue: prefs.object(forKey: "symbols") as? Bool ?? true)
        _pattern = State(initialValue: prefs.string(forKey: "pattern") ?? Generator.defaultPattern)
    }

    private func refresh() {
        copied = false
        visible = false
        failure = nil
        do {
            secret = try memorable
                ? Generator.memorable(pattern, words: DictionaryFile.words)
                : Generator.random(length: length, numbers: numbers, special: symbols)
        } catch {
            secret = ""
            failure = error.localizedDescription
        }
    }

    private func copy() {
        do {
            try Clipboard.copy(secret, to: .general)
            let prefs = Preferences.shared
            if memorable {
                if rememberPattern { prefs.set(pattern, forKey: "pattern") }
            } else {
                if rememberLength { prefs.set(length, forKey: "length") }
                if rememberOptions {
                    prefs.set(numbers, forKey: "numbers")
                    prefs.set(symbols, forKey: "symbols")
                }
            }
            failure = nil
            visible = false
            copied = true
            if closeOnCopy { NSApp.terminate(nil) }
        } catch { failure = error.localizedDescription }
    }

    private var customFormat: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Formato personalizado").font(.headline)
            TextField("Formato", text: $pattern, axis: .vertical)
                .font(.system(.body, design: .monospaced)).lineLimit(2...4)
                .onSubmit { if !secret.isEmpty { copy() } }
            Text("{word}  {word:capitalize}  {word:lowercase}  {word:uppercase}\n{number:4}  {symbol:2}  {random:8}")
                .font(.system(.caption, design: .monospaced)).foregroundStyle(.secondary)
            if pattern.trimmingCharacters(in: .whitespacesAndNewlines) != pattern {
                Text("Se conservarán los espacios al principio o al final.").foregroundStyle(.orange)
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                Picker("Tipo", selection: $memorable) {
                    Text("Aleatoria").tag(false)
                    Text("Memorable").tag(true)
                }.pickerStyle(.segmented).labelsHidden()
                Button { settings.toggle() } label: { Image(systemName: "gearshape") }
                    .buttonStyle(.borderless).help("Ajustes y copia rápida")
                    .keyboardShortcut(",", modifiers: .command)
                    .popover(isPresented: $settings) { SettingsView().defaultAppStorage(Preferences.shared) }
            }
            if memorable { customFormat }
            else { Options(length: $length, numbers: $numbers, symbols: $symbols) }
            HStack(spacing: 12) {
                ScrollView(.horizontal, showsIndicators: true) {
                    Text(visible ? secret : String(repeating: "•", count: min(18, secret.count)))
                        .font(.system(.title3, design: .monospaced)).lineLimit(1).fixedSize()
                        .privacySensitive()
                }
                Button { visible.toggle() } label: {
                    Image(systemName: visible ? "eye.slash" : "eye")
                }.help(visible ? "Ocultar" : "Mostrar").disabled(secret.isEmpty)
                Button(action: refresh) { Image(systemName: "arrow.clockwise") }
                    .keyboardShortcut("r", modifiers: .command).help("Generar otra (⌘R)")
            }
            .buttonStyle(.borderless).padding(14)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
            if let failure { Text(failure).foregroundStyle(.red) }
            HStack {
                if copied {
                    Label("Copiada", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                } else if !secret.isEmpty {
                    Text("\(secret.count) caracteres").foregroundStyle(.secondary)
                }
                Spacer()
                Button(action: copy) { Label("Copiar contraseña", systemImage: "doc.on.doc") }
                    .controlSize(.large).keyboardShortcut(.defaultAction).disabled(secret.isEmpty)
            }
        }
        .padding(22).frame(width: 476).fixedSize(horizontal: false, vertical: true)
        .onExitCommand { NSApp.terminate(nil) }
        .onAppear(perform: refresh)
        .onChange(of: memorable) { refresh() }
        .onChange(of: length) { refresh() }
        .onChange(of: numbers) { refresh() }
        .onChange(of: symbols) { refresh() }
        .onChange(of: pattern) { refresh() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in
            visible = false
        }
    }
}
