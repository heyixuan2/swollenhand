import Foundation

/// Forces are drawn on a logarithmic scale, on which a sofa and a stone table both fit.
enum ForceScale {
    static let range = 0.03...3.0

    static func position(_ g: Double) -> Double {
        let g = min(max(g, range.lowerBound), range.upperBound)
        return log(g / range.lowerBound) / log(range.upperBound / range.lowerBound)
    }

    static func value(at position: Double) -> Double {
        range.lowerBound * pow(range.upperBound / range.lowerBound, min(max(position, 0), 1))
    }
}

/// A force as the app writes it, such as 0.44 g.
func force(_ g: Double) -> String { String(format: "%.2f g", g) }
