
/// South/North Indian zodiac chart SVG renderer used by report pages.
public struct ZodiacChartSVG {
    public var width: Int
    public var height: Int
    public var displayStyle: DisplayContext.EHoroscopeChartDisplayStyle
    public var centerText: String
    public var reportCaption: String?
    public var hideCenterText: Bool
    public var signItems: [Int: [String]]

    public init(
        signItems: [Int: [String]],
        centerText: String = "",
        reportCaption: String? = nil,
        displayStyle: DisplayContext.EHoroscopeChartDisplayStyle = .SouthIndian,
        width: Int = 345,
        height: Int = 345,
        hideCenterText: Bool = false
    ) {
        self.signItems = signItems
        self.centerText = centerText
        self.reportCaption = reportCaption
        self.displayStyle = displayStyle
        self.width = width
        self.height = height
        self.hideCenterText = hideCenterText
    }

    /// Appends a body display label to `sign` (1…12).
    @discardableResult
    public mutating func addBody(_ displayName: String, to sign: Int) -> Self {
        signItems[sign, default: []].append(displayName)
        return self
    }

    public init(
        horoscope: Horoscope,
        display: DisplayContext,
        centerText: String = "",
        reportCaption: String? = nil,
        displayStyle: DisplayContext.EHoroscopeChartDisplayStyle? = nil
    ) {
        var items: [Int: [String]] = [:]
        for graha in horoscope.grahas {
            let sign = graha.sidereal.sign?.Number ?? graha.longi.toZodiacSignNumber()
            items[sign, default: []].append(Self.grahaText(graha, display: display))
        }
        self.init(
            signItems: items,
            centerText: centerText.isEmpty ? horoscope.name : centerText,
            reportCaption: reportCaption,
            displayStyle: displayStyle ?? display.HoroscopeChartDisplayStyle
        )
    }

    public static func divisional(
        _ placements: [GrahaId: Int],
        horoscope: Horoscope? = nil,
        display: DisplayContext,
        centerText: String,
        displayStyle: DisplayContext.EHoroscopeChartDisplayStyle? = nil
    ) -> ZodiacChartSVG {
        var items: [Int: [String]] = [:]
        for id in VedicChart.standardBodies {
            guard let sign = placements[id] else { continue }
            if let graha = horoscope?.graha(id) {
                items[sign, default: []].append(Self.grahaText(graha, display: display))
            } else {
                items[sign, default: []].append(TextReportFormatting.grahaAbbr(id, display: display))
            }
        }
        return ZodiacChartSVG(
            signItems: items,
            centerText: centerText,
            displayStyle: displayStyle ?? display.HoroscopeChartDisplayStyle
        )
    }

    public static func ashtakavarga(
        values: [Int],
        centerText: String,
        displayStyle: DisplayContext.EHoroscopeChartDisplayStyle = .SouthIndian
    ) -> ZodiacChartSVG {
        var items: [Int: [String]] = [:]
        for (index, value) in values.enumerated() {
            items[index + 1] = ["\(value)"]
        }
        return ZodiacChartSVG(
            signItems: items,
            centerText: centerText,
            displayStyle: displayStyle,
            width: 200,
            height: 200,
            hideCenterText: centerText.isEmpty
        )
    }

    public func rendered() -> String {
        var svg = SVGDocument(width: width, height: height)
 // The chart is drawn `Self.margin` points smaller than the canvas; centre
 // it so the left/right (and top/bottom) margins are equal.
        svg.translate = (x: Double(width - chartSide) / 2.0, y: Double(height - chartSide) / 2.0)
        switch displayStyle {
        case .NorthIndian:
            drawNorthIndianChart(on: &svg)
        case .SouthIndian, .WesternWheel:
            drawSouthIndianChart(on: &svg)
        }
        return svg.rendered()
    }

    private static let margin = 20
    private var chartSide: Int { min(width, height) - Self.margin }

    private func drawSouthIndianChart(on svg: inout SVGDocument) {
        let chartWidth = Double(chartSide)
        let chartHeight = Double(chartSide)
        let cellWidth = chartWidth / 4.0
        let cellHeight = chartHeight / 4.0

        svg.filledRectangle(x: 0, y: 0, width: chartWidth, height: chartHeight)

        for (sign, rect) in Self.southIndianRects(cellWidth: cellWidth, cellHeight: cellHeight) {
            svg.rectangle(x: rect.x, y: rect.y, width: rect.width, height: rect.height)
            drawItems(signItems[sign] ?? [], in: rect, on: &svg)
        }

        svg.rectangle(x: 0, y: 0, width: chartWidth, height: chartHeight)
        drawCenterText(on: &svg, x: chartWidth / 2.0, y: chartHeight / 2.0)
    }

    private func drawNorthIndianChart(on svg: inout SVGDocument) {
        let chartWidth = Double(chartSide)
        let chartHeight = Double(chartSide)
        let xCenter = chartWidth / 2.0
        let yCenter = chartHeight / 2.0
        let wCenter = 15.0

        svg.filledRectangle(x: 0, y: 0, width: chartWidth, height: chartHeight)
        svg.rectangle(x: 0, y: 0, width: chartWidth, height: chartHeight)

        let lines = [
            (xCenter - wCenter, yCenter - wCenter, xCenter + wCenter, yCenter - wCenter),
            (xCenter + wCenter, yCenter - wCenter, xCenter + wCenter, yCenter + wCenter),
            (xCenter + wCenter, yCenter + wCenter, xCenter - wCenter, yCenter + wCenter),
            (xCenter - wCenter, yCenter + wCenter, xCenter - wCenter, yCenter - wCenter),
            (0.0, 0.0, xCenter - wCenter, yCenter - wCenter),
            (chartWidth, 0.0, xCenter + wCenter, yCenter - wCenter),
            (chartWidth, chartHeight, xCenter + wCenter, yCenter + wCenter),
            (0.0, chartHeight, xCenter - wCenter, yCenter + wCenter),
            (chartWidth / 2.0, 0.0, chartWidth, chartHeight / 2.0),
            (chartWidth / 2.0, chartHeight, chartWidth, chartHeight / 2.0),
            (chartWidth / 2.0, chartHeight, 0.0, chartHeight / 2.0),
            (chartWidth / 2.0, 0.0, 0.0, chartHeight / 2.0),
        ]
        for line in lines {
            svg.line(x1: line.0, y1: line.1, x2: line.2, y2: line.3)
        }

        for (sign, rect) in Self.northIndianRects(chartWidth: chartWidth, chartHeight: chartHeight) {
            drawItems(signItems[sign] ?? [], in: rect, on: &svg)
        }

        drawCenterText(on: &svg, x: xCenter, y: yCenter)
    }

    private func drawCenterText(on svg: inout SVGDocument, x: Double, y: Double) {
        guard !hideCenterText, !centerText.isEmpty else { return }
        svg.multilineText(centerText, x: x, y: y, fontSize: 13)
    }

    private func drawItems(_ items: [String], in rect: Rect, on svg: inout SVGDocument) {
        let positions = Self.itemPositions(in: rect)
        for (offset, item) in items.enumerated() {
            let position = positions[offset % positions.count]
            svg.text(item, x: position.x, y: position.y, fontSize: 12)
        }
    }

    private static func grahaText(_ graha: any Graha, display: DisplayContext) -> String {
        VedicPlanetAttributes.displayAbbr(for: graha, display: display)
    }

    private static func southIndianRects(cellWidth: Double, cellHeight: Double) -> [(Int, Rect)] {
        [
            (12, Rect(0, 0, cellWidth, cellHeight)),
            (1, Rect(cellWidth, 0, cellWidth, cellHeight)),
            (2, Rect(2 * cellWidth, 0, cellWidth, cellHeight)),
            (3, Rect(3 * cellWidth, 0, cellWidth, cellHeight)),
            (4, Rect(3 * cellWidth, cellHeight, cellWidth, cellHeight)),
            (5, Rect(3 * cellWidth, 2 * cellHeight, cellWidth, cellHeight)),
            (6, Rect(3 * cellWidth, 3 * cellHeight, cellWidth, cellHeight)),
            (7, Rect(2 * cellWidth, 3 * cellHeight, cellWidth, cellHeight)),
            (8, Rect(cellWidth, 3 * cellHeight, cellWidth, cellHeight)),
            (9, Rect(0, 3 * cellHeight, cellWidth, cellHeight)),
            (10, Rect(0, 2 * cellHeight, cellWidth, cellHeight)),
            (11, Rect(0, cellHeight, cellWidth, cellHeight)),
        ]
    }

    private static func northIndianRects(chartWidth: Double, chartHeight: Double) -> [(Int, Rect)] {
        [
            (1, Rect(chartWidth * 3.0 / 8.0, chartHeight / 8.0, chartWidth / 4.0, chartHeight / 4.0)),
            (2, Rect(chartWidth / 8.0, 0, chartWidth / 4.0, chartHeight / 8.0)),
            (3, Rect(0, chartHeight / 8.0, chartWidth / 8.0, chartHeight / 4.0)),
            (4, Rect(chartWidth / 8.0, chartHeight * 3.0 / 8.0, chartWidth / 4.0, chartHeight / 4.0)),
            (5, Rect(0, chartHeight * 5.0 / 8.0, chartWidth / 8.0, chartHeight / 4.0)),
            (6, Rect(chartWidth / 8.0, chartHeight * 7.0 / 8.0, chartWidth / 4.0, chartHeight / 8.0)),
            (7, Rect(chartWidth * 3.0 / 8.0, chartHeight * 5.0 / 8.0, chartWidth / 4.0, chartHeight / 4.0)),
            (8, Rect(chartWidth * 5.0 / 8.0, chartHeight * 7.0 / 8.0, chartWidth / 4.0, chartHeight / 8.0)),
            (9, Rect(chartWidth * 7.0 / 8.0, chartHeight * 5.0 / 8.0, chartWidth / 8.0, chartHeight / 4.0)),
            (10, Rect(chartWidth * 5.0 / 8.0, chartHeight * 3.0 / 8.0, chartWidth / 4.0, chartHeight / 4.0)),
            (11, Rect(chartWidth * 7.0 / 8.0, chartHeight / 8.0, chartWidth / 8.0, chartHeight / 4.0)),
            (12, Rect(chartWidth * 5.0 / 8.0, 0, chartWidth / 4.0, chartHeight / 8.0)),
        ]
    }

    private static func itemPositions(in rect: Rect) -> [(x: Double, y: Double)] {
        [
            (rect.x + rect.width * 0.30, rect.y + rect.height * 0.50),
            (rect.x + rect.width * 0.60, rect.y + rect.height * 0.80),
            (rect.x + rect.width * 0.00 + 4, rect.y + rect.height * 0.80),
            (rect.x + rect.width * 0.00 + 4, rect.y + rect.height * 0.20),
            (rect.x + rect.width * 0.60, rect.y + rect.height * 0.20),
            (rect.x + rect.width * 0.60, rect.y + rect.height * 0.50),
            (rect.x + rect.width * 0.30, rect.y + rect.height * 0.80),
            (rect.x + rect.width * 0.00 + 4, rect.y + rect.height * 0.50),
            (rect.x + rect.width * 0.30, rect.y + rect.height * 0.20),
        ]
    }

    private struct Rect {
        let x: Double
        let y: Double
        let width: Double
        let height: Double

        init(_ x: Double, _ y: Double, _ width: Double, _ height: Double) {
            self.x = x
            self.y = y
            self.width = width
            self.height = height
        }
    }
}

extension ZodiacChartSVG: ReportRenderable {
    public func register(in report: inout TextReport) -> ReportRenderableRef {
        let caption = resolvedImageCaption(fallback: centerText.isEmpty ? "Chart" : centerText)
        let index = report.registerSVGAsset(svg: rendered(), caption: caption)
        return ReportRenderableRef(caption: reportCaption, kind: .image(index))
    }
}
