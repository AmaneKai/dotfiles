import CoreGraphics
import Foundation

let normalWindowLayer = 0

func onScreenPositions() -> [String: CGPoint] {
    let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
    guard let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else {
        return [:]
    }
    var positions: [String: CGPoint] = [:]
    for info in list where info[kCGWindowLayer as String] as? Int == normalWindowLayer {
        guard let number = info[kCGWindowNumber as String] as? Int,
              let boundsInfo = info[kCGWindowBounds as String] as? NSDictionary,
              let bounds = CGRect(dictionaryRepresentation: boundsInfo) else { continue }
        positions[String(number)] = bounds.origin
    }
    return positions
}
