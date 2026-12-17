import Foundation

/// Version numbers as the update check compares them.
public enum ReleaseVersion {
    /// Numeric comparison, component by component, so 1.0.10 is newer than
    /// 1.0.9 where a string comparison says otherwise. A missing component
    /// counts as 0, so 1.0 and 1.0.0 are the same version. A suffix such as
    /// "-hotfix" after a number is ignored, so "1.0.4-hotfix" reads as 1.0.4.
    public static func isNewer(_ candidate: String, than current: String) -> Bool {
        func components(_ version: String) -> [Int] {
            version.split(separator: ".").map { Int($0.prefix(while: \.isNumber)) ?? 0 }
        }
        let a = components(candidate)
        let b = components(current)
        for index in 0..<max(a.count, b.count) {
            let x = index < a.count ? a[index] : 0
            let y = index < b.count ? b[index] : 0
            if x != y { return x > y }
        }
        return false
    }
}
