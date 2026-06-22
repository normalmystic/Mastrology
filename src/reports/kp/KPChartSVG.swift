
/// South Indian KP rasi chart SVG renderer used by KP report pages.
///
/// Bodies are stored per sign (not display strings) and drawn in a vertical stack
/// with the highest longitude at the bottom of each sign cell.
public struct KPChartSVG {
    public struct Body: Sendable {
        public enum Kind: Sendable, Equatable {
            case graha(GrahaId)
            case cusp(house: Int)
        }

        public let kind: Kind
        public let longitude: Double

        public init(kind: Kind, longitude: Double) {
            self.kind = kind
            self.longitude = longitude
        }
    }

    public var width: Int
    public var height: Int
    public var centerText: String
    public var reportCaption: String?
    public var hideCenterText: Bool
    public var signItems: [Int: [Body]]
    public var horoscope: Horoscope
    public var display: DisplayContext

    public init(
        signItems: [Int: [Body]],
        horoscope: Horoscope,
        display: DisplayContext,
        centerText: String = "",
        reportCaption: String? = nil,
        width: Int = 345,
        height: Int = 345,
        hideCenterText: Bool = false
    ) {
        self.signItems = signItems
        self.horoscope = horoscope
        self.display = display
        self.centerText = centerText
        self.reportCaption = reportCaption
        self.width = width
        self.height = height
        self.hideCenterText = hideCenterText
    }

    public init(
        horoscope: Horoscope,
        display: DisplayContext,
        cusps: [KPHouseCusp]? = nil,
        centerText: String = "",
        reportCaption: String? = nil,
        width: Int = 345,
        height: Int = 345,
        hideCenterText: Bool = false
    ) {
        let cusps = cusps ?? horoscope.bodies
            .compactMap { $0 as? KPHouseCusp }
            .sorted { $0.code < $1.code }

        var items: [Int: [Body]] = [:]
        for graha in horoscope.grahas {
            let sign = graha.sidereal.sign?.Number ?? graha.longi.toZodiacSignNumber()
            items[sign, default: []].append(
                Body(kind: .graha(graha.code), longitude: graha.longi.value)
            )
        }
        for cusp in cusps {
            let sign = cusp.sidereal.sign?.Number ?? cusp.longi.toZodiacSignNumber()
            items[sign, default: []].append(
                Body(kind: .cusp(house: cusp.code), longitude: cusp.longi.value)
            )
        }
        for sign in items.keys {
            items[sign]?.sort { $0.longitude > $1.longitude }
        }

        self.init(
            signItems: items,
            horoscope: horoscope,
            display: display,
            centerText: centerText.isEmpty ? horoscope.name : centerText,
            reportCaption: reportCaption,
            width: width,
            height: height,
            hideCenterText: hideCenterText
        )
    }

    /// Appends a body to `sign` (1…12), keeping entries sorted by longitude descending.
    @discardableResult
    public mutating func addBody(_ body: Body, to sign: Int) -> Self {
        var items = signItems[sign, default: []]
        items.append(body)
        items.sort { $0.longitude > $1.longitude }
        signItems[sign] = items
        return self
    }

    /// Appends a house cusp to its occupied sign.
    @discardableResult
    public mutating func addCusp(_ cusp: KPHouseCusp, to sign: Int? = nil) -> Self {
        let sign = sign ?? cusp.sidereal.sign?.Number ?? cusp.longi.toZodiacSignNumber()
        return addBody(Body(kind: .cusp(house: cusp.code), longitude: cusp.longi.value), to: sign)
    }

    public func rendered() -> String {
        var svg = SVGDocument(width: width, height: height)
        svg.translate = (x: Double(width - chartSide) / 2.0, y: Double(height - chartSide) / 2.0)
        drawSouthIndianChart(on: &svg)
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
            drawBodies(signItems[sign] ?? [], in: rect, on: &svg)
        }

        svg.rectangle(x: 0, y: 0, width: chartWidth, height: chartHeight)
        drawCenterText(on: &svg, x: chartWidth / 2.0, y: chartHeight / 2.0)
    }

    private func drawCenterText(on svg: inout SVGDocument, x: Double, y: Double) {
        guard !hideCenterText, !centerText.isEmpty else { return }
        svg.multilineText(centerText, x: x, y: y, fontSize: 13)
    }

    private func drawBodies(_ bodies: [Body], in rect: Rect, on svg: inout SVGDocument) {
        guard !bodies.isEmpty else { return }

        let fontSize = 10
        let lineHeight = 12.0
        let bottomPadding = 6.0
        let x = rect.x + rect.width / 2.0
        let bottomY = rect.y + rect.height - bottomPadding

        for (index, body) in bodies.enumerated() {
            let y = bottomY - Double(index) * lineHeight
            svg.text(
                label(for: body),
                x: x,
                y: y,
                anchor: "middle",
                dominantBaseline: "auto",
                fontSize: fontSize
            )
        }
    }

    private func label(for body: Body) -> String {
        switch body.kind {
        case .graha(let id):
            guard let graha = horoscope.graha(id) else {
                let sign = Degree(body.longitude).toZodiacSign(with: display)
                return "\(TextReportFormatting.grahaAbbr(id, display: display)) \(formattedLongitude(body.longitude, in: sign))"
            }
            let sign = graha.sidereal.sign ?? graha.longi.toZodiacSign(with: display)
            let abbr = VedicPlanetAttributes.displayAbbr(for: graha, display: display)
            return "\(abbr) \(formattedLongitude(body.longitude, in: sign))"
        case .cusp(let house):
            guard let cusp = KPLookup.cusp(house, in: horoscope) else {
                let sign = Degree(body.longitude).toZodiacSign(with: display)
                return "C\(house) \(formattedLongitude(body.longitude, in: sign))"
            }
            let sign = cusp.sidereal.sign ?? cusp.longi.toZodiacSign(with: display)
            return "\(cusp.abbr) \(formattedLongitude(body.longitude, in: sign))"
        }
    }

    private func formattedLongitude(_ longitude: Double, in sign: ZodiacSign) -> String {
        var offset = longitude - sign.start
        if offset < 0 { offset += 30 }
        if offset >= 30 { offset -= 30 }
        let hms = HMSInfo(offset)
        return String(format: "%2d-%2d'", hms.hour, hms.minute)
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

extension KPChartSVG: ReportRenderable {
    public func register(in report: inout TextReport) -> ReportRenderableRef {
        let caption = resolvedImageCaption(fallback: centerText.isEmpty ? "Chart" : centerText)
        let index = report.registerSVGAsset(svg: rendered(), caption: caption)
        return ReportRenderableRef(caption: reportCaption, kind: .image(index))
    }
}
