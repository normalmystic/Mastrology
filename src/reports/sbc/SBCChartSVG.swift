
/// Sarvato Bhadra Chakra 9x9 SVG renderer.
public struct SBCChartSVG: @unchecked Sendable {
    public var canvas: SBCCanvas
    public var width: Int
    public var height: Int
    public var reportCaption: String?

    public init(
        canvas: SBCCanvas,
        width: Int = 900,
        height: Int = 900,
        reportCaption: String? = "Sarvato Bhadra Chakra chart"
    ) {
        self.canvas = canvas
        self.width = width
        self.height = height
        self.reportCaption = reportCaption
    }

    public func rendered() -> String {
        var svg = SVGDocument(width: width, height: height)
        let cellWidth = Double(width) / 9.0
        let cellHeight = Double(height) / 9.0
        let bodiesByCell = bodyLabelsByCell()

        svg.filledRectangle(x: 0, y: 0, width: Double(width), height: Double(height))

        for cell in 1...81 {
            let row = (cell - 1) / 9
            let column = (cell - 1) % 9
            let x = Double(column) * cellWidth
            let y = Double(row) * cellHeight
            svg.rectangle(x: x, y: y, width: cellWidth, height: cellHeight, fill: Self.fillColor(for: cell))

            let labels = canvas.consonents[cell: cell]
            let bodies = bodiesByCell[cell] ?? []
            if let edge = Self.starEdge(row: row, column: column, cell: cell) {
                drawStarLabels(labels, edge: edge, x: x, y: y, width: cellWidth, height: cellHeight, on: &svg)
                drawInteriorLabels(
                    bodies,
                    x: x + edge.interiorOffset.x,
                    y: y + edge.interiorOffset.y,
                    width: cellWidth - edge.interiorReduction.width,
                    height: cellHeight - edge.interiorReduction.height,
                    on: &svg
                )
            } else {
                drawInteriorLabels(labels + bodies, x: x, y: y, width: cellWidth, height: cellHeight, on: &svg)
            }
        }

        return svg.rendered()
    }

    private static let starBandHeight = 20.0
    private static let starSideBandWidth = 28.0

    private static let starCellNumbers: Set<Int> = [
        2, 3, 4, 5, 6, 7, 8,
        10, 18,
        19, 27,
        28, 36,
        37, 45,
        46, 54,
        55, 63,
        64, 72,
        74, 75, 76, 77, 78, 79, 80,
    ]

    private static let vowelFill = "#e3f3f8"
    private static let nakshatraFill = "#fff7cf"
    private static let consonantFill = "#f2e6b0"
    private static let signFill = "#f7ddb1"
    private static let tithiFill = "#e8a0a0"
    private static let centerFill = "#ffffff"

    private static func fillColor(for cell: Int) -> String {
        let row = (cell - 1) / 9
        let col = (cell - 1) % 9
        let ring = min(row, col, 8 - row, 8 - col)
        let isRingCorner = (row == ring || row == 8 - ring) && (col == ring || col == 8 - ring)

        switch ring {
        case 0:
            return isRingCorner ? vowelFill : nakshatraFill
        case 1:
            return isRingCorner ? vowelFill : consonantFill
        case 2:
 // Sign band — light orange/tan; ring corners are vowels.
            return isRingCorner ? vowelFill : signFill
        case 3:
 // Tithi / weekday band — red; ring corners are vowels.
            return isRingCorner ? vowelFill : tithiFill
        case 4:
            return centerFill
        default:
            return vowelFill
        }
    }

    private enum StarEdge {
        case top
        case bottom
        case left
        case right

        var interiorOffset: (x: Double, y: Double) {
            switch self {
            case .top: return (0, SBCChartSVG.starBandHeight)
            case .bottom: return (0, 0)
            case .left: return (SBCChartSVG.starSideBandWidth, 0)
            case .right: return (0, 0)
            }
        }

        var interiorReduction: (width: Double, height: Double) {
            switch self {
            case .top, .bottom: return (0, SBCChartSVG.starBandHeight)
            case .left, .right: return (SBCChartSVG.starSideBandWidth, 0)
            }
        }
    }

    private static func starEdge(row: Int, column: Int, cell: Int) -> StarEdge? {
        guard starCellNumbers.contains(cell) else { return nil }
        if row == 0 { return .top }
        if row == 8 { return .bottom }
        if column == 0 { return .left }
        if column == 8 { return .right }
        return .top
    }

    private func bodyLabelsByCell() -> [Int: [String]] {
        var result: [Int: [String]] = [:]
        for graha in canvas.h.grahas {
            guard let star = graha.sidereal.star as? Nakshatra28,
                  let cell = Self.cellNumber(for: star.code)
            else { continue }
            let label = graha.abbr
            result[cell, default: []].append(label)
        }
        return result
    }

    private func drawStarLabels(
        _ items: [String],
        edge: StarEdge,
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        on svg: inout SVGDocument
    ) {
        guard !items.isEmpty else { return }
        for (index, item) in items.enumerated() {
            let labelOffset = Double(index * 10)
            switch edge {
            case .top:
                svg.text(item, x: x + width / 2.0, y: y + 13.0 + labelOffset, anchor: "middle", fontSize: 10)
            case .bottom:
                svg.text(item, x: x + width / 2.0, y: y + height - 7.0 - labelOffset, anchor: "middle", fontSize: 10)
            case .left:
                svg.text(
                    item,
                    x: x + 13.0 + labelOffset,
                    y: y + height / 2.0,
                    anchor: "middle",
                    dominantBaseline: "central",
                    fontSize: 10,
                    rotation: -90
                )
            case .right:
                svg.text(
                    item,
                    x: x + width - 13.0 - labelOffset,
                    y: y + height / 2.0,
                    anchor: "middle",
                    dominantBaseline: "central",
                    fontSize: 10,
                    rotation: -90
                )
            }
        }
        drawStarSeparator(edge: edge, x: x, y: y, width: width, height: height, on: &svg)
    }

    private func drawStarSeparator(
        edge: StarEdge,
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        on svg: inout SVGDocument
    ) {
        switch edge {
        case .top:
            svg.line(x1: x + 4.0, y1: y + Self.starBandHeight, x2: x + width - 4.0, y2: y + Self.starBandHeight, stroke: "#8a7a3e", strokeWidth: 0.5)
        case .bottom:
            svg.line(x1: x + 4.0, y1: y + height - Self.starBandHeight, x2: x + width - 4.0, y2: y + height - Self.starBandHeight, stroke: "#8a7a3e", strokeWidth: 0.5)
        case .left:
            svg.line(x1: x + Self.starSideBandWidth, y1: y + 4.0, x2: x + Self.starSideBandWidth, y2: y + height - 4.0, stroke: "#8a7a3e", strokeWidth: 0.5)
        case .right:
            svg.line(x1: x + width - Self.starSideBandWidth, y1: y + 4.0, x2: x + width - Self.starSideBandWidth, y2: y + height - 4.0, stroke: "#8a7a3e", strokeWidth: 0.5)
        }
    }

    private func drawInteriorLabels(
        _ items: [String],
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        on svg: inout SVGDocument
    ) {
        let positions = [
            (x + width * 0.30, y + height * 0.50),
            (x + width * 0.60, y + height * 0.50),
            (x + width * 0.60, y + height * 0.80),
            (x + width * 0.30, y + height * 0.80),
            (x + 4, y + height * 0.80),
            (x + 4, y + height * 0.50),
            (x + 4, y + height * 0.20),
            (x + width * 0.30, y + height * 0.20),
            (x + width * 0.60, y + height * 0.20),
        ]

        for (index, item) in items.enumerated() {
            let position = positions[index % positions.count]
            svg.text(item, x: position.0, y: position.1, fontSize: 12)
        }
    }

    private static func cellNumber(for star: Nakshatra28.Name) -> Int? {
        switch star {
        case .Krittika: return 2
        case .Rohini: return 3
        case .Mrigarirsa: return 4
        case .Aridra: return 5
        case .Punarvasu: return 6
        case .Pushya: return 7
        case .Aslesha: return 8
        case .Bharani: return 10
        case .Makha: return 18
        case .Aswini: return 19
        case .PoorvaPhalguni: return 27
        case .Revati: return 28
        case .UttaraPhalguni: return 36
        case .UttaraBhadra: return 37
        case .Hasta: return 45
        case .PoorvaBhadra: return 46
        case .Chittra: return 54
        case .Satabisha: return 55
        case .Swati: return 63
        case .Dhanishta: return 64
        case .Vishaka: return 72
        case .Sravana: return 74
        case .Abhijit: return 75
        case .UttaraShada: return 76
        case .PoorvaShada: return 77
        case .Moola: return 78
        case .Jyestha: return 79
        case .Anuradha: return 80
        case .Unknown: return nil
        }
    }
}

extension SBCChartSVG: ReportRenderable {
    public func register(in report: inout TextReport) -> ReportRenderableRef {
        let caption = resolvedImageCaption()
        let index = report.registerSVGAsset(svg: rendered(), caption: caption)
        return ReportRenderableRef(caption: reportCaption, kind: .image(index))
    }
}
