import Testing
@testable import Mastrology

@Suite("Lexicon")
struct LexiconTests {
    let lex = SearchLexicon.shared

    @Test func bodySynonyms() {
        #expect(lex.body("sun") == .sun)
        #expect(lex.body("su") == .sun)
        #expect(lex.body("JUP") == .jupiter)
        #expect(lex.body("nope") == nil)
    }

    @Test func signSynonyms() {
        #expect(lex.sign("aries") == .aries)
        #expect(lex.sign("lib") == .libra)
        #expect(lex.sign("sign8") == .scorpio)
    }

    @Test func weekdayResolves() {
        #expect(lex.weekday("monday") != nil)
    }

    @Test func registrationExtends() {
        var custom = SearchLexicon()
        custom.registerBody("surya", .sun)
        #expect(custom.body("surya") == .sun)
 // Defaults remain.
        #expect(custom.body("sun") == .sun)
    }
}
