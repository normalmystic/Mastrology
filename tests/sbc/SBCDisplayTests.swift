import Testing
@testable import Mastrology

@Suite("SBC — display names and grid labels")
struct SBCDisplayTests {

    @Test("Vedha names match the reference NameLookup output")
    func vedhaNames() {
        #expect(SBCNameLookup.vedhaName(.front) == "Front")
        #expect(SBCNameLookup.vedhaName(.left) == "Left")
        #expect(SBCNameLookup.vedhaName(.right) == "Right")
        #expect(SBCNameLookup.vedhaName(.none) == "")
        #expect(VedhaType.front.sbcDisplayName == "Front")
    }

    @Test("SBC consonent grid preserves the reference 81-cell layout")
    func consonentGrid() {
        let provider = SBCDisplayNameProvider(.init())
        let consonents = provider.consonents()

        #expect(consonents.cells.count == 81)
        #expect(consonents.text(at: 1) == "A")
        #expect(consonents.text(at: 2) == "Krittika")
        #expect(consonents.text(at: 28) == "Revati")
        #expect(consonents.text(at: 30) == "Ar")
        #expect(consonents[cell: 32] == ["SUN", "TUE"])
        #expect(consonents[cell: 42] == ["MON", "WED"])
        #expect(consonents.text(at: 81) == "E")
    }

    @Test("Tamil display context intentionally reuses the English SBC grid")
    func tamilUsesEnglishGrid() {
        var display = DisplayContext()
        display.Bodies.DisplayLanguage = .Tamil

        let consonents = SBCDisplayNameProvider(display).consonents()

        #expect(consonents.text(at: 2) == "Krittika")
        #expect(consonents.text(at: 30) == "Ar")
    }
}
