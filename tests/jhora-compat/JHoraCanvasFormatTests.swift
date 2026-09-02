// JHoraCanvasFormatTests.swift
// Verifies that JHoraCanvas produces JHora-compatible text output
// matching the structure of the Gandhi fixtures (chart_data.txt / divisionals.txt).

import Testing
import Foundation
@testable import Mastrology

@Suite("JHoraCanvas format parity")
struct JHoraCanvasFormatTests {

    /// Gandhi birth: October 2, 1869, 7:20:00 AM, Porbandar (69E49, 21N37).
    private func gandhiCanvas() -> JHoraCanvas {
        let place = Place("Porbandar", longitude: 69.8167, latitude: 21.6333, timezoneOffsetHours: 4.6556)
        let moment = Moment(1869, 10, 2, 7, 20, 0, place)
        let options = VedicCalculationOptions()
        options.calcBehavior = .jhora
        let ctx = VedicContext(options: options, place: place)
        return JHoraCanvas(name: "Mahatma Gandhi", for: moment, vedicContext: ctx)
    }

    // MARK: - chart_data.txt structure

    @Test("chartDataText contains header section")
    func chartDataHeader() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Mahatma Gandhi"))
        #expect(text.contains("Date:"))
        #expect(text.contains("Time:"))
        #expect(text.contains("Time Zone:"))
        #expect(text.contains("Place:"))
        #expect(text.contains("Altitude:"))
    }

    @Test("chartDataText contains panchang section")
    func chartDataPanchang() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Lunar Yr-Mo:"))
        #expect(text.contains("Tithi:"))
        #expect(text.contains("Vedic Weekday:"))
        #expect(text.contains("Nakshatra:"))
        #expect(text.contains("Yoga:"))
        #expect(text.contains("Karana:"))
        #expect(text.contains("Hora Lord:"))
        #expect(text.contains("Mahakala Hora:"))
        #expect(text.contains("Kaala Lord:"))
    }

    @Test("chartDataText contains sunrise/sunset/janma ghatis")
    func chartDataSunTime() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Sunrise:"))
        #expect(text.contains("Sunset:"))
        #expect(text.contains("Janma Ghatis:"))
    }

    @Test("chartDataText contains ayanamsa and sidereal time")
    func chartDataAyanamsa() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Ayanamsa:"))
        #expect(text.contains("Sidereal Time:"))
    }

    @Test("chartDataText contains body table with header")
    func chartDataBodyTable() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Body"))
        #expect(text.contains("Longitude"))
        #expect(text.contains("Nakshatra"))
        #expect(text.contains("Pada"))
        #expect(text.contains("Rasi"))
        #expect(text.contains("Navamsa"))
        #expect(text.contains("Lagna"))
    }

    @Test("chartDataText contains chara karakas section")
    func chartDataCharaKarakas() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Chara karaka"))
        #expect(text.contains("AK"))
        #expect(text.contains("AmK"))
        #expect(text.contains("BK"))
        #expect(text.contains("MK"))
        #expect(text.contains("PiK"))
        // PK is "PuK" and GK is "JK" in the KarakaPopulator abbreviations
        #expect(text.contains("PuK") || text.contains("PK"))
        #expect(text.contains("JK") || text.contains("GK"))
        #expect(text.contains("DK"))
    }

    @Test("chartDataText contains ashtakavarga section")
    func chartDataAshtakavarga() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Ashtakavarga of Rasi Chart:"))
        #expect(text.contains("Sodhya Pinda"))
        #expect(text.contains("Rasi Pinda"))
        #expect(text.contains("Graha Pinda"))
    }

    @Test("chartDataText contains shadbala section with IshtaPhala/KashtaPhala")
    func chartDataShadbala() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Shadbala"))
        #expect(text.contains("IshtaPhala"))
        #expect(text.contains("KashtaPhala"))
        #expect(text.contains("% Strength"))
    }

    @Test("chartDataText contains vaiseshikamsas section")
    func chartDataVaiseshikamsas() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Vaiseshikamsas"))
        #expect(text.contains("Dasa Varga (10)"))
        #expect(text.contains("Shodasa Varga (16)"))
    }

    @Test("chartDataText contains vimsopaka section")
    func chartDataVimsopaka() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Vimsopaka"))
        #expect(text.contains("Sapta Varga (7)"))
        #expect(text.contains("Shad Varga (6)"))
    }

    @Test("chartDataText contains avasthas section")
    func chartDataAvasthas() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Age"))
        #expect(text.contains("Alertness (D-1)"))
        #expect(text.contains("Mood (D-1)"))
    }

    @Test("chartDataText contains activity section")
    func chartDataActivity() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Planet  Activity"))
    }

    @Test("chartDataText contains South Indian ASCII charts")
    func chartDataSouthIndianCharts() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Rasi"))
        #expect(text.contains("Navamsa"))
        #expect(text.contains("D-9"))
        #expect(text.contains("D-2 (US)"))
        #expect(text.contains("D-3 (Trd)"))
        #expect(text.contains("D-60 (Trd)"))
        // Check for ASCII chart border (a line of + and - characters)
        #expect(text.contains("+") && text.contains("---"))
    }

    @Test("chartDataText contains dasa sections")
    func chartDataDasas() {
        let text = gandhiCanvas().chartDataText()
        #expect(text.contains("Vimsottari Dasa"))
        #expect(text.contains("Moola Dasa"))
        #expect(text.contains("Ashtottari Dasa"))
        #expect(text.contains("Kalachakra Dasa"))
        #expect(text.contains("Narayana Dasa"))
        #expect(text.contains("Sudasa"))
    }

    // MARK: - divisionals.txt structure

    @Test("divisionalsText contains header with D-columns")
    func divisionalsHeader() {
        let text = gandhiCanvas().divisionalsText()
        #expect(text.contains("Body"))
        #expect(text.contains("D-1"))
        #expect(text.contains("D-9"))
        #expect(text.contains("D-10 (Trd)"))
        #expect(text.contains("D-2 (US)"))
        #expect(text.contains("D-60 (Trd)"))
        #expect(text.contains("D-10 x D-9"))
        #expect(text.contains("D-0"))
        #expect(text.contains("D-81"))
        #expect(text.contains("D-108"))
        #expect(text.contains("D-144"))
    }

    @Test("divisionalsText contains body rows")
    func divisionalsBodyRows() {
        let text = gandhiCanvas().divisionalsText()
        #expect(text.contains("Lagna"))
        #expect(text.contains("Sun"))
        #expect(text.contains("Moon"))
        #expect(text.contains("Mars"))
        #expect(text.contains("Mercury"))
        #expect(text.contains("Jupiter"))
        #expect(text.contains("Venus"))
        #expect(text.contains("Saturn"))
        #expect(text.contains("Rahu"))
        // Ketu is named "Kethu" in the GrahaId enum
        #expect(text.contains("Kethu") || text.contains("Ketu"))
    }

    @Test("divisionalsText contains compact cell format like 6Li28")
    func divisionalsCompactCells() {
        let text = gandhiCanvas().divisionalsText()
        // Cells should be in format like "6Li28" (degree + sign abbr + minutes)
        // Check that at least some cells contain sign abbreviations
        #expect(text.contains("Ar") || text.contains("Ta") || text.contains("Ge"))
        #expect(text.contains("Cn") || text.contains("Le") || text.contains("Vi"))
        #expect(text.contains("Li") || text.contains("Sc") || text.contains("Sg"))
        #expect(text.contains("Cp") || text.contains("Aq") || text.contains("Pi"))
    }

    @Test("divisionalsText D-0 column is always 0Ar00")
    func divisionalsD0Column() {
        let text = gandhiCanvas().divisionalsText()
        #expect(text.contains("0Ar00"))
    }

    @Test("divisionalsText contains special bodies")
    func divisionalsSpecialBodies() {
        let text = gandhiCanvas().divisionalsText()
        #expect(text.contains("Maandi"))
        #expect(text.contains("Gulika"))
        #expect(text.contains("Bhava Lagna"))
        #expect(text.contains("Hora Lagna"))
        #expect(text.contains("Ghati Lagna"))
    }
}
