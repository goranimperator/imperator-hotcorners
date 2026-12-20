import AppKit
import Combine
import Observation
import HotCornersCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var panel: MenuBarPanel!
    private var panelVisibilityObserver: NSObjectProtocol?
    private var store: HotCornerStore!
    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.appearance = NSAppearance(named: .darkAqua)
        UserDefaults.standard.set(0, forKey: "AppleAccentColor")
        ProcessInfo.processInfo.setValue("Imperator HotCorners", forKey: "processName")

        store = HotCornerStore(backend: CoreDockBackend.system())
        #if DEBUG
        // The fake keeps its snapshot in memory, so a fake run can never leave
        // corners behind for a later run on the real Dock.
        if let fake = makeDebugBackend() { store = HotCornerStore(backend: fake, defaults: InMemoryStorage()) }
        #endif

        // The menu bar icon first: a Dock that does not answer can block a read
        // for 3 s. The first read happens when the panel opens.
        setupStatusItem()
        setupPanel()

        store.$problem
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.panel.layoutChanged() }
            .store(in: &cancellables)

        UpdateChecker.shared.start()
        observeUpdateStatus()

        if CommandLine.arguments.contains("--readme-screenshot") {
            openPanelForScreenshot()
        }
    }

    /// `make readme-screenshot`: opens the panel without a click and prints its
    /// window number, so the Makefile can capture exactly that window with
    /// `screencapture -l` (the real window, material and corners included, not a
    /// render). The Dock is only read, never written; the Makefile quits the app.
    private func openPanelForScreenshot() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self else { return }
            self.showPanel()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                print("panel-window \(self.panel.windowNumber)")
                fflush(stdout)
            }
        }
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        guard let button = statusItem.button else { return }
        button.image = StatusItemIcon.make()
        button.toolTip = "Imperator HotCorners"
        button.setAccessibilityLabel("Imperator HotCorners")
        button.action = #selector(togglePanel)
        button.target = self
    }

    private func setupPanel() {
        panel = MenuBarPanel(
            content: PopoverContentView(
                store: store,
                dismissAction: { [weak self] in self?.closePanel() },
                quitAction: { NSApplication.shared.terminate(nil) },
                layoutChanged: { [weak self] in self?.panel.layoutChanged() }),
            width: PopoverContentView.width)
        panel.onClose = { [weak self] in self?.statusItem.button?.highlight(false) }
        // The panel also hides with the app (hidesOnDeactivate), which is not a
        // close, so the pressed look follows the panel's visibility as well.
        panelVisibilityObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.didChangeOcclusionStateNotification, object: panel, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, !self.panel.isVisible else { return }
                self.statusItem.button?.highlight(false)
            }
        }
    }

    @objc private func togglePanel() {
        // Brandbook 18.1: the panel is the whole state. Nothing closes it on the
        // click itself, because a click in the menu bar is never read as an
        // outside click, so `isShown` is the honest answer here.
        if panel.isShown { closePanel() } else { showPanel() }
    }

    private func showPanel() {
        guard let button = statusItem.button else { return }
        // Settings may have changed since the panel was last open.
        store.refresh()
        LaunchAtLogin.shared.refresh()
        panel.show(from: button)
        // Active and key, or AppKit draws the switches in their inactive grey and
        // Escape goes to the app in front (brandbook 6.1).
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKey()
        // Pressed while the panel is open, like the system's own menu bar items.
        // After the click's own tracking, which would otherwise clear it. The
        // panel can already be closed again by then, and a highlight set after
        // that would stay on with nothing open.
        DispatchQueue.main.async { [weak self] in
            guard let self, self.panel.isShown else { return }
            button.highlight(true)
        }
    }

    private func closePanel() {
        guard panel.isShown else { return }
        panel.close()
    }

    /// The update row can appear while the panel is open (Check Now, or the
    /// launch check finishing late), so the panel refits to it.
    private func observeUpdateStatus() {
        withObservationTracking {
            _ = UpdateChecker.shared.status
        } onChange: { [weak self] in
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    self?.panel.layoutChanged()
                    self?.observeUpdateStatus()
                }
            }
        }
    }
}
