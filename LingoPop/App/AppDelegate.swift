import AppKit
import SwiftUI
import Carbon.HIToolbox

final class AppDelegate: NSObject, NSApplicationDelegate {
    let settingsStore = SettingsStore()
    private var statusItem: NSStatusItem?
    private var hotKeyRef: EventHotKeyRef?
    private let panelController = PanelController()

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusBar()
        registerGlobalHotKey()
        AccessibilityHelper.requestPermission()
    }

    // MARK: - Status Bar

    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        guard let button = statusItem?.button else { return }
        button.image = NSImage(systemSymbolName: "text.bubble", accessibilityDescription: "LingoPop")

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Translate Selection", action: #selector(triggerAction), keyEquivalent: "t"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Settings...", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit LingoPop", action: #selector(quitApp), keyEquivalent: "q"))
        statusItem?.menu = menu
    }

    // MARK: - Global Hot Key (Cmd+Shift+T)

    private func registerGlobalHotKey() {
        let hotKeyID = EventHotKeyID(signature: OSType(0x4C50), id: 1) // "LP"
        let keyCode: UInt32 = UInt32(kVK_ANSI_T)
        let modifiers: UInt32 = UInt32(cmdKey | shiftKey)

        var ref: EventHotKeyRef?
        let status = RegisterEventHotKey(keyCode, modifiers, hotKeyID, GetApplicationEventTarget(), 0, &ref)
        guard status == noErr else { return }
        hotKeyRef = ref

        var eventSpec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let selfPtr = Unmanaged.passUnretained(self).toOpaque()
        InstallEventHandler(GetApplicationEventTarget(), { (_, event, userData) -> OSStatus in
            guard let userData else { return OSStatus(eventNotHandledErr) }
            let delegate = Unmanaged<AppDelegate>.fromOpaque(userData).takeUnretainedValue()
            delegate.handleHotKey()
            return noErr
        }, 1, &eventSpec, selfPtr, nil)
    }

    private func handleHotKey() {
        Task { @MainActor in
            guard let text = AccessibilityHelper.getSelectedText(), !text.isEmpty else { return }
            panelController.show(with: text, settings: settingsStore)
        }
    }

    // MARK: - Menu Actions

    @objc private func triggerAction() {
        handleHotKey()
    }

    @objc private func openSettings() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
