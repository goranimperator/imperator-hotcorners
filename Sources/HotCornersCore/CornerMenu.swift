import Foundation

public struct CornerMenuItem: Equatable, Sendable {
    public let setting: CornerSetting
    /// AppKit shows an alternate only while exactly `setting.modifiers` are held.
    public let isAlternate: Bool

    public init(setting: CornerSetting, isAlternate: Bool) {
        self.setting = setting
        self.isAlternate = isAlternate
    }

    public var title: String { setting.title }
}

/// The pop-up's menu as pure data: System Settings' sections and order, each
/// action followed by its 15 modifier alternates. The same for every corner and
/// every value: the closed pop-up shows the current value on its own.
public enum CornerMenu {
    public static let sections: [[CornerMenuItem]] = HotCornerAction.menuSections.map { group in
        group.flatMap { action -> [CornerMenuItem] in
            let base = CornerMenuItem(setting: CornerSetting(action: action, modifiers: []), isAlternate: false)
            if action == .noAction { return [base] }
            return [base] + CornerModifiers.allCombinations.map {
                CornerMenuItem(setting: CornerSetting(action: action, modifiers: $0), isAlternate: true)
            }
        }
    }
}
