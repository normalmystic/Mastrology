import Testing
@testable import Mastrology

@Suite("Vedic house extras")
struct HouseExtrasTests {
    @Test("Argala returns JHora-style argala and virodhargala rows")
    func argalaRows() {
        let chart = VedicChart(Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let rows = chart.argala()

        #expect(rows.count == 12)
        #expect(rows.first?.argala.keys.sorted() == [2, 4, 5, 11])
        #expect(rows.first?.virodhargala.keys.sorted() == [3, 9, 10, 12])
    }

    @Test("Baadhaka table Matches golden constants")
    func baadhaka() {
        let chart = VedicChart(Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let aries = chart.baadhaka(for: 1)

        #expect(aries?.baadhakaSign == 11)
        #expect(aries?.planets == [.saturn, .rahu])
        #expect(chart.baadhaka() != nil)
    }

    @Test("Marakas and longevity markers are surfaced")
    func marakasAndLongevityMarkers() {
        let chart = VedicChart(Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let marakas = chart.marakas()
        let markers = chart.longevityMarkers()

        #expect(!marakas.isEmpty)
        #expect(markers != nil)
        #expect(markers.map { (1...12).contains($0.rudraSign.rawValue) } ?? false)
        #expect(markers.map { $0.trishoolaSigns.count == 3 } ?? false)
    }
}
