import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let id = Bundle.main.bundleIdentifier
        if id == Preferences.domain + ".copy" {
            do {
                try Clipboard.copy(Preferences.quick(in: Preferences.shared), to: .general)
                let toast = NSPanel(contentRect: .init(x: 0, y: 0, width: 224, height: 52),
                                    styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
                toast.contentView = NSHostingView(rootView:
                    Label("Contraseña copiada", systemImage: "checkmark.circle.fill")
                        .font(.headline).padding().background(.regularMaterial, in: Capsule()))
                toast.backgroundColor = .clear
                toast.isOpaque = false
                toast.ignoresMouseEvents = true
                toast.level = .floating
                toast.hidesOnDeactivate = false
                toast.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
                toast.center()
                toast.orderFrontRegardless()
                window = toast
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { NSApp.terminate(nil) }
            } catch {
                NSAlert(error: error).runModal()
                NSApp.terminate(nil)
            }
            return
        }

        let menu = NSMenu()
        let edit = NSMenu()
        for (title, action, key) in [
            ("Deshacer", "undo:", "z"), ("Cortar", "cut:", "x"), ("Copiar", "copy:", "c"),
            ("Pegar", "paste:", "v"), ("Seleccionar todo", "selectAll:", "a"),
            ("Cerrar", "performClose:", "w"), ("Salir", "terminate:", "q")
        ] { edit.addItem(withTitle: title, action: Selector(action), keyEquivalent: key) }
        menu.addItem(withTitle: "Edición", action: nil, keyEquivalent: "").submenu = edit
        NSApp.mainMenu = menu
        let view = Panel(memorable: id == Preferences.domain + ".memorable")
            .defaultAppStorage(Preferences.shared)
        let panel = NSWindow(contentViewController: NSHostingController(rootView: view))
        panel.styleMask = [.titled, .closable]
        panel.title = "Password Generator"
        panel.isMovableByWindowBackground = true
        panel.level = .floating
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        panel.isReleasedWhenClosed = false
        panel.center()
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate()
        window = panel
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
if Bundle.main.bundleIdentifier == Preferences.domain + ".copy" {
    app.setActivationPolicy(.accessory)
}
app.run()
