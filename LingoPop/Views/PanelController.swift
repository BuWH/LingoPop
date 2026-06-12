import AppKit
import SwiftUI

final class PanelController {
    private var panel: NSPanel?
    private var actionPicker: NSPanel?

    @MainActor
    func show(with text: String, settings: SettingsStore) {
        guard settings.isConfigured else {
            showNotConfiguredAlert()
            return
        }
        showActionPicker(text: text, settings: settings)
    }

    @MainActor
    private func showActionPicker(text: String, settings: SettingsStore) {
        dismissAll()

        let pickerView = ActionPickerView(
            text: text,
            settings: settings,
            onSelect: { [weak self] mode in
                self?.dismissPicker()
                self?.showResultPanel(text: text, mode: mode, settings: settings)
            },
            onDismiss: { [weak self] in
                self?.dismissAll()
            }
        )

        let hostingView = NSHostingView(rootView: pickerView)
        hostingView.frame = NSRect(x: 0, y: 0, width: 220, height: 100)

        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 220, height: 100),
            styleMask: [.nonactivatingPanel, .titled, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.contentView = hostingView
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isOpaque = false

        positionNearMouse(panel)
        panel.orderFrontRegardless()

        self.actionPicker = panel
    }

    @MainActor
    private func showResultPanel(text: String, mode: ActionMode, settings: SettingsStore) {
        let resultView = ResultPanelView(
            text: text,
            mode: mode,
            settings: settings,
            onDismiss: { [weak self] in
                self?.dismissAll()
            }
        )

        let hostingView = NSHostingView(rootView: resultView)
        let width: CGFloat = mode == .japaneseHelper ? 420 : 380
        let height: CGFloat = mode == .japaneseHelper ? 480 : 320
        hostingView.frame = NSRect(x: 0, y: 0, width: width, height: height)

        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: width, height: height),
            styleMask: [.nonactivatingPanel, .titled, .closable, .fullSizeContentView, .resizable],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.contentView = hostingView
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isOpaque = false
        panel.minSize = NSSize(width: 300, height: 200)

        positionNearMouse(panel)
        panel.orderFrontRegardless()

        self.panel = panel
    }

    @MainActor
    private func positionNearMouse(_ window: NSWindow) {
        let mouseLocation = NSEvent.mouseLocation
        let screenFrame = NSScreen.main?.visibleFrame ?? .zero
        let windowSize = window.frame.size

        var x = mouseLocation.x - windowSize.width / 2
        var y = mouseLocation.y + 10

        // Keep within screen bounds
        x = max(screenFrame.minX + 8, min(x, screenFrame.maxX - windowSize.width - 8))
        y = max(screenFrame.minY + 8, min(y, screenFrame.maxY - windowSize.height - 8))

        window.setFrameOrigin(NSPoint(x: x, y: y))
    }

    @MainActor
    private func dismissPicker() {
        actionPicker?.close()
        actionPicker = nil
    }

    @MainActor
    func dismissAll() {
        actionPicker?.close()
        actionPicker = nil
        panel?.close()
        panel = nil
    }

    @MainActor
    private func showNotConfiguredAlert() {
        let alert = NSAlert()
        alert.messageText = "LingoPop Not Configured"
        alert.informativeText = "Please set your API key and endpoint in Settings."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Open Settings")
        alert.addButton(withTitle: "Cancel")

        if alert.runModal() == .alertFirstButtonReturn {
            NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        }
    }
}
