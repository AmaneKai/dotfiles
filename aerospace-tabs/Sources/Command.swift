import Foundation

enum Command: String, CaseIterable {
    case refresh, next, prev
    case moveNext = "move-next"
    case movePrev = "move-prev"
    case splitSideBySide = "split-side-by-side"
    case splitStacked = "split-stacked"

    var offset: Int {
        switch self {
        case .next, .moveNext: 1
        case .prev, .movePrev: -1
        case .refresh, .splitSideBySide, .splitStacked: 0
        }
    }

    var splitLayout: String? {
        switch self {
        case .splitSideBySide: "h_tiles"
        case .splitStacked: "v_tiles"
        default: nil
        }
    }

    var movesWindow: Bool { self == .moveNext || self == .movePrev }

    var notificationName: Notification.Name { Notification.Name(notificationPrefix + rawValue) }
}
