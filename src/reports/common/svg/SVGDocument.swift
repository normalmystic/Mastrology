
import Foundation

/// Minimal SVG document builder for report chart views.
public struct SVGDocument: Sendable {
    public let width: Int
    public let height: Int

 /// Optional translation applied to all drawn content, used to centre a
 /// drawing that is smaller than the canvas.
    public var translate: (x: Double, y: Double)?

    private var elements: [String] = []

    public init(width: Int, height: Int) {
        self.width = width
        self.height = height
    }

    public mutating func rectangle(
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        stroke: String = "black",
        fill: String = "none",
        strokeWidth: Double = 1
    ) {
        elements.append(
            "<rect x='\(fmt(x))' y='\(fmt(y))' width='\(fmt(width))' height='\(fmt(height))' style='fill:\(fill);stroke:\(stroke);stroke-width:\(fmt(strokeWidth));'/>"
        )
    }

    public mutating func filledRectangle(
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        fill: String = "white"
    ) {
        elements.append(
            "<rect x='\(fmt(x))' y='\(fmt(y))' width='\(fmt(width))' height='\(fmt(height))' style='fill:\(fill);'/>"
        )
    }

    public mutating func line(
        x1: Double,
        y1: Double,
        x2: Double,
        y2: Double,
        stroke: String = "black",
        strokeWidth: Double = 1,
        dash: [Double]? = nil
    ) {
        var style = "stroke:\(stroke);stroke-width:\(fmt(strokeWidth));"
        if let dash, !dash.isEmpty {
            style += "stroke-dasharray:\(dash.map(fmt).joined(separator: ","));"
        }
        elements.append(
            "<line x1='\(fmt(x1))' y1='\(fmt(y1))' x2='\(fmt(x2))' y2='\(fmt(y2))' style='\(style)'/>"
        )
    }

    public mutating func circle(
        cx: Double,
        cy: Double,
        radius: Double,
        stroke: String = "black",
        fill: String = "white",
        strokeWidth: Double = 1
    ) {
        elements.append(
            "<circle cx='\(fmt(cx))' cy='\(fmt(cy))' r='\(fmt(radius))' style='fill:\(fill);stroke:\(stroke);stroke-width:\(fmt(strokeWidth));'/>"
        )
    }

    public mutating func text(
        _ value: String,
        x: Double,
        y: Double,
        anchor: String? = nil,
        dominantBaseline: String? = nil,
        fontSize: Int = 12,
        rotation: Double? = nil
    ) {
        var attributes = "x='\(fmt(x))' y='\(fmt(y))' font-family='Arial, Helvetica, sans-serif' font-size='\(fontSize)'"
        if let anchor { attributes += " text-anchor='\(anchor)'" }
        if let dominantBaseline { attributes += " dominant-baseline='\(dominantBaseline)'" }
        if let rotation { attributes += " transform='rotate(\(fmt(rotation)),\(fmt(x)),\(fmt(y)))'" }
        elements.append("<text \(attributes)>\(Self.escape(value))</text>")
    }

    /// Renders one or more lines centred at `(x, y)`, splitting on newline characters.
    public mutating func multilineText(
        _ value: String,
        x: Double,
        y: Double,
        anchor: String? = "middle",
        fontSize: Int = 12,
        lineSpacing: Double = 1.2
    ) {
        let lines = value
            .split(separator: "\n", omittingEmptySubsequences: true)
            .map(String.init)
        guard !lines.isEmpty else { return }

        if lines.count == 1 {
            text(lines[0], x: x, y: y, anchor: anchor, dominantBaseline: "central", fontSize: fontSize)
            return
        }

        let lineHeight = Double(fontSize) * lineSpacing
        let startY = y - (Double(lines.count - 1) * lineHeight) / 2.0
        for (index, line) in lines.enumerated() {
            text(
                line,
                x: x,
                y: startY + Double(index) * lineHeight,
                anchor: anchor,
                dominantBaseline: "central",
                fontSize: fontSize
            )
        }
    }

    public func rendered() -> String {
        let open = "<svg width='\(width)' height='\(height)' viewBox='0 0 \(width) \(height)' xmlns='http://www.w3.org/2000/svg'>"
        if let translate {
            return ([open, "<g transform='translate(\(fmt(translate.x)),\(fmt(translate.y)))'>"]
                + elements
                + ["</g>", "</svg>"])
                .joined(separator: "\n")
        }
        return ([open] + elements + ["</svg>"]).joined(separator: "\n")
    }

    private func fmt(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    static func escape(_ value: String) -> String {
        value
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "'", with: "&apos;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }
}
