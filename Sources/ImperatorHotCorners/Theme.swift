import AppKit
import Observation
import ServiceManagement
import SwiftUI

enum AppColors {
    static let brand = Color(red: 0xa0 / 255.0, green: 0x18 / 255.0, blue: 0x18 / 255.0)
    /// Brandbook 2.3: the panel content background overlay.
    static let popoverBackground = Color.black.opacity(0.15)
}

/// Brandbook 7.2: the login item behind the Open at Login switch, one shared value.
@MainActor
@Observable
final class LaunchAtLogin {
    static let shared = LaunchAtLogin()

    private(set) var isEnabled = SMAppService.mainApp.status == .enabled
    @ObservationIgnored private var observer: NSObjectProtocol?
    /// Each read takes a ticket, and only the newest may write: a read started before a
    /// click could otherwise land after it and turn the switch back.
    @ObservationIgnored private var generation = 0

    /// One observer for the whole app: each switch used to refresh on every activation.
    private init() {
        observer = NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
    }

    /// Asks the login items service off the main thread; the answer lands on main.
    func refresh() {
        generation += 1
        let ticket = generation
        Task {
            let enabled = await Self.readStatus()
            guard ticket == generation, isEnabled != enabled else { return }
            isEnabled = enabled
        }
    }

    @concurrent
    nonisolated private static func readStatus() async -> Bool {
        return SMAppService.mainApp.status == .enabled
    }

    /// The click, and the only path that writes.
    func set(_ enabled: Bool) {
        isEnabled = enabled   // the switch follows the click at once
        let service = SMAppService.mainApp
        do {
            if enabled { try service.register() } else { try service.unregister() }
        } catch {}
        // A login item switched off in System Settings needs the user's approval there.
        if enabled, service.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
        refresh()   // what macOS did, not what was asked
    }
}

struct LaunchAtLoginToggle: View {
    private let login = LaunchAtLogin.shared

    var body: some View {
        let isOn = login.isEnabled
        // Brand book 7.2: 8pt from the label to the drawn switch, scaled from the
        // label's side.
        HStack(spacing: 8) {
            Text("Open at Login")
                .font(.caption)
                .foregroundStyle(.primary)
            // A binding with an action, not an onChange revert: resetting the
            // switch after a failed register would fire onChange again and
            // unregister what nobody asked to remove.
            Toggle("Open at Login", isOn: Binding(get: { isOn }, set: { login.set($0) }))
                .brandSwitch(anchor: .leading)
        }
        // Brandbook 7.2: the scaled switch keeps a 24pt layout height. Holding the
        // row to 16pt gives the footer the same 12pt gap as every other band.
        .frame(height: 16)
        // Login Items can change in System Settings: read macOS again whenever it shows.
        .onAppear { login.refresh() }
    }
}

/// Brandbook 7.1: a button has no hover state. Full opacity at all times; the
/// only feedback is 0.7 while the mouse button is held down.
struct PressedButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.primary)
            .opacity(isEnabled ? (configuration.isPressed ? 0.7 : 1.0) : 0.4)
    }
}

extension View {
    /// Brandbook 7.2's switch: the system switch scaled to 0.55, brand tint, no
    /// label, and no frame, since a frame would only add invisible padding.
    ///
    /// Scaling leaves the layout frame at full size, 54 pt wide, so a switch
    /// scaled from its centre sits 12 pt inside whatever it is aligned to. At the
    /// right end of a row, `anchor: .trailing` puts its drawn edge on the row's;
    /// beside its label, as Open at Login, `anchor: .leading` starts the drawing
    /// where the box starts, so the HStack's 8pt is the gap as drawn.
    func brandSwitch(anchor: UnitPoint = .center) -> some View {
        toggleStyle(.switch)
            .scaleEffect(0.55, anchor: anchor)
            .tint(AppColors.brand)
            .labelsHidden()
    }
}
