import Foundation

extension BinaryInteger {
    var yenString: String {
        "¥" + formatted(.number.grouping(.automatic))
    }
}

extension BinaryFloatingPoint {
    var yenString: String {
        let rounded = Int(self)
        return rounded.yenString
    }
}

