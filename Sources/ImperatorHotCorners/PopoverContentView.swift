import AppKit
import HotCornersCore
import SwiftUI

/// Header, corner grid with the disable switch under it, footer. Brandbook 9.1 and 9.2.
struct PopoverContentView: View {
    /// Wider than the brandbook's 340: two columns of pop-ups need 176 pt each
    /// for "Disable Screen Saver" at regular size, and 340 leaves 150.
    static let width: CGFloat = 400
    static let padding: CGFloat = 16
    static let columnSpacing: CGFloat = 12
    static let offOpacity = 0.3
    static let settingsURL = URL(string: "x-apple.systempreferences:com.apple.Desktop-Settings.extension")!

    @ObservedObject var store: HotCornerStore
    let dismissAction: () -> Void
    let quitAction: () -> Void
    /// Set only by `--render-preview`, to draw the update row without the network.
    var previewUpdate: UpdateChecker.Release? = nil
    /// Tells the panel to re-measure after the UPDATES accordion opens or closes.
    var layoutChanged: () -> Void = {}

    /// Drawn once. The header is rebuilt on every state change and the glyph
    /// never varies.
    private static let headerIcon = StatusItemIcon.make(size: 16)

    var body: some View {
        VStack(spacing: 0) {
            headerView
            Divider()
            VStack(alignment: .leading, spacing: 12) {
                if let problem = store.problem { notice(for: problem) }
                // Until the Dock has answered once there is nothing true to show,
                // and placeholder corners would read as real ones.
                if store.hasReadDock {
                    cornerGrid
                    disableRow
                }
            }
            .padding(.horizontal, Self.padding)
            .padding(.vertical, 12)
            Divider()
            UpdatesAccordion(preview: previewUpdate, layoutChanged: layoutChanged)
            Divider()
            footerView
        }
        .frame(width: Self.width)
        .fixedSize(horizontal: false, vertical: true)
        .background(AppColors.popoverBackground)
    }

    private var headerView: some View {
        HStack(alignment: .center, spacing: 8) {
            // Brandbook 16.1 keeps the sigil out of the header; this is the
            // app's own glyph, the same one the menu bar item draws.
            Image(nsImage: Self.headerIcon)
                .renderingMode(.template)
                .foregroundStyle(.white)
                // Brand book 9.1: the frame glyph is drawn 1pt inside its 16pt image on each side (measured on a capture);
                // pulled out so it sits 16pt from the panel edge and 8pt from the
                // name as drawn.
                .padding(.horizontal, -1)

            Text("Imperator HotCorners")
                .font(.headline)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    /// The switch acts on all four corners, so it sits under them with the
    /// action in its name instead of in the header. On means every corner is
    /// off; the store's own flag runs the other way.
    private var disableRow: some View {
        HStack {
            Text("Disable HotCorners")
                // Brandbook 3.2: labels are 13 pt regular.
                .font(.system(size: 13))
            Spacer()
            Toggle("Disable HotCorners", isOn: Binding(get: { !store.isEnabled }, set: { store.setEnabled(!$0) }))
                .brandSwitch(anchor: .trailing)
                .disabled(!store.canEdit)
                .accessibilityLabel("Disable HotCorners")
        }
        // Brandbook 7.2: the scaled switch keeps a 24pt layout height; the row is
        // held to 16pt so the gaps around it match the rest of the panel.
        .frame(height: 16)
        // The whole row is the target, not only the switch.
        .contentShape(Rectangle())
        .onTapGesture {
            guard store.canEdit else { return }
            store.setEnabled(!store.isEnabled)
        }

    }

    // The grid mirrors the screen: a pop-up sits where its corner is.
    private var cornerGrid: some View {
        Grid(horizontalSpacing: Self.columnSpacing, verticalSpacing: 8) {
            GridRow {
                popUp(.topLeft)
                popUp(.topRight)
            }
            GridRow {
                popUp(.bottomLeft)
                popUp(.bottomRight)
            }
        }
        // With the corners disabled, the grid fades as one. It all stays usable,
        // so corners can be set up before the switch goes off again.
        .opacity(store.isEnabled ? 1 : Self.offOpacity)
    }

    private func popUp(_ corner: Corner) -> some View {
        CornerPopUp(corner: corner,
                    setting: store.layout[corner],
                    isEnabled: store.canEdit) { store.choose($0, for: corner) }
            .frame(width: CornerPopUp.columnWidth)
    }

    @ViewBuilder
    private func notice(for problem: HotCornerStore.Problem) -> some View {
        switch problem {
        case .apiMissing:
            noticeBox(title: "Hot corners can\u{2019}t be changed here",
                      body: "This version of macOS doesn\u{2019}t let other apps change hot corners. "
                          + "You can still set them in System Settings.",
                      buttonTitle: "Open Desktop & Dock Settings") { NSWorkspace.shared.open(Self.settingsURL) }
        case .dockNotResponding:
            noticeBox(title: "Can\u{2019}t read hot corners",
                      body: "The Dock didn\u{2019}t answer. It usually comes back within a few seconds.",
                      buttonTitle: "Try Again") { store.refresh() }
        case .writeFailed(let corner):
            noticeBox(title: "The \(corner.shortName) corner didn\u{2019}t change",
                      body: "The Dock kept the old setting. Try again, or set it in System Settings.",
                      buttonTitle: "Open Desktop & Dock Settings") { NSWorkspace.shared.open(Self.settingsURL) }
        }
    }

    /// Text is `.primary` and `.secondary`, not brand red: red on this panel is
    /// below the 4.5:1 caption text needs. The action is brandbook 7.1's full-width
    /// red button, the same one as Imperator AirDrop's Open AirDrop.
    private func noticeBox(title: String, body: String, buttonTitle: String,
                           action: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(body)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(action: action) {
                Text(buttonTitle)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background { RoundedRectangle(cornerRadius: 6, style: .continuous).fill(AppColors.brand) }
                    .contentShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            }
            .buttonStyle(PressedButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var footerView: some View {
        HStack {
            LaunchAtLoginToggle()

            Spacer()

            // The panel sits at the pop-up menu level, above ordinary windows,
            // so it closes first or the About panel would open behind it.
            Button {
                dismissAction()
                AboutPanel.show()
            } label: {
                Text("About")
                    .font(.caption)
            }
            .buttonStyle(PressedButtonStyle())
            .help("About Imperator HotCorners")

            Button(action: quitAction) {
                Text("Quit")
                    .font(.caption)
            }
            .buttonStyle(PressedButtonStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

/// The update checker's two rows behind an `UPDATES` accordion, collapsed, as the
/// last band of the body above the footer divider (brandbook 7.4 and
/// UPDATE-CHECKER.md). No animation: the panel resizes its window instantly, so an
/// animated disclosure would stand the panel open around an empty gap. It opens
/// itself once per launch when an update first appears, because this row is the
/// only place an available update shows if notifications are denied. `preview` is
/// set only by `--render-preview`, to draw the available state without the network.
struct UpdatesAccordion: View {
    var preview: UpdateChecker.Release? = nil
    let layoutChanged: () -> Void

    @State private var expanded: Bool
    @State private var autoExpanded = false

    init(preview: UpdateChecker.Release? = nil, layoutChanged: @escaping () -> Void) {
        self.preview = preview
        self.layoutChanged = layoutChanged
        _expanded = State(initialValue: preview != nil)
    }

    private var available: UpdateChecker.Release? { preview ?? UpdateChecker.shared.available }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                expanded.toggle()
            } label: {
                HStack {
                    // Stays .secondary whatever the status. Brandbook 7.4: #A01818
                    // measures 1.04:1 on this material against the 4.5:1 WCAG AA asks
                    // of small text, so red reads worse than the grey it replaces.
                    // The accordion opening itself carries the news.
                    Text("Updates".uppercased())
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.secondary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(expanded ? 90 : 0))
                }
                // Padding inside the label, so the whole band is the click target
                // and not only the 11 pt line of text.
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, expanded ? 0 : 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Updates")
            .accessibilityValue(expanded ? "expanded" : "collapsed")

            if expanded {
                UpdateRows(available: available)
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 12)
            }
        }
        .onChange(of: expanded) { _, _ in remeasure() }
        .onChange(of: UpdateChecker.shared.status) { _, _ in
            autoExpandIfNeeded()
            remeasure()
        }
        // The launch check usually finishes before the panel is first drawn, so no
        // change is ever seen: look once when the view appears as well.
        .onAppear { autoExpandIfNeeded() }
    }

    private func autoExpandIfNeeded() {
        guard available != nil, !autoExpanded else { return }
        autoExpanded = true
        expanded = true
    }

    /// After the state has flipped and rendered, so the panel measures the body it
    /// is about to show rather than the one it is leaving.
    private func remeasure() {
        DispatchQueue.main.async { layoutChanged() }
    }
}

/// The daily check's switch on one row, its last result, Download when there is an
/// update, and Check Now on the next. Check Now runs even with the switch off
/// because it is asked for. The panel has no settings window, so this is where
/// they live.
struct UpdateRows: View {
    let available: UpdateChecker.Release?
    @AppStorage(UpdateChecker.enabledKey) private var checkForUpdates = true

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text("Check for updates")
                    .font(.caption)
                    .foregroundStyle(.primary)
                Spacer()
                Toggle("Check for updates", isOn: $checkForUpdates)
                    .brandSwitch(anchor: .trailing)
                    .onChange(of: checkForUpdates) { _, on in
                        if on { UpdateChecker.shared.checkIfDue() }
                    }
            }
            // Brandbook 7.2: held to 16pt, as every row with a switch.
            .frame(height: 16)

            HStack(spacing: 8) {
                Text(status)
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
                    .lineLimit(1)
                Spacer()
                if let available {
                    Button(action: { UpdateChecker.open(available.page) }) {
                        Text("Download")
                            .font(.caption)
                    }
                    .buttonStyle(PressedButtonStyle())
                }
                Button(action: { Task { await UpdateChecker.shared.check() } }) {
                    Text("Check Now")
                        .font(.caption)
                }
                .buttonStyle(PressedButtonStyle())
                .disabled(UpdateChecker.shared.status == .checking)
            }
        }
    }

    /// The last result, with the running version.
    private var status: String {
        if let available { return "Version \(available.version) is available" }
        let current = UpdateChecker.currentVersion
        switch UpdateChecker.shared.status {
        case .idle: return "Version \(current)"
        case .checking: return "Checking\u{2026}"
        case .upToDate: return "Up to date, version \(current)"
        case .failed: return "Could not reach GitHub"
        case .available(let release): return "Version \(release.version) is available"
        }
    }
}
