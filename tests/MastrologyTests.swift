import Testing
@testable import Mastrology

// Smoke test that the Mastrology module builds and is importable by the test
// target. Substantive coverage lives under tests/JHora-compat/.
@Test func moduleImports() {
    let cycle = NakshatraSubLordCycle()
    #expect(cycle.totalDasaLength == 120)
}

@Test func fromLastWeekCreatesChronologicalRange() {
    let end = Moment(2022, 2, 22, 10, 55, 0, Places.Tamil.Trichy)
    let range = end.FromLastWeek()

    #expect(range.start.date < range.end.date)
    #expect(range.end.date == end.date)
}
