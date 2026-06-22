import Testing
@testable import Mastrology

@Suite("Parser smoke")
struct ParserSmokeTests {
    let parser = PegexQueryParser()

    @Test func singleFact() throws {
        let e = try parser.parse("moon in aries")
        guard case .fact = e else { Issue.record("expected fact, got \(e.description)"); return }
        #expect(e.description.contains("aries"))
    }

    @Test func andOrPrecedence() throws {
        let e = try parser.parse("moon in aries and sun in leo or mars is retrograde")
 // or is lowest precedence → top node is or(and(...), fact)
        guard case .or(let l, _) = e else { Issue.record("expected top-level or, got \(e.description)"); return }
        guard case .and = l else { Issue.record("expected and on left, got \(l.description)"); return }
    }

    @Test func notPrefix() throws {
        let e = try parser.parse("not saturn is retrograde")
        guard case .not = e else { Issue.record("expected not, got \(e.description)"); return }
    }

    @Test func grouping() throws {
        let e = try parser.parse("(moon in aries or moon in taurus) and not saturn is retrograde")
        guard case .and(let l, let r) = e else { Issue.record("expected and, got \(e.description)"); return }
        guard case .or = l else { Issue.record("expected or on left, got \(l.description)"); return }
        guard case .not = r else { Issue.record("expected not on right, got \(r.description)"); return }
    }

    @Test func comparison() throws {
        let e = try parser.parse("saturn longitude > 280")
        guard case .fact(let f) = e else { Issue.record("expected fact"); return }
        #expect(f is ComparisonFact)
    }

    @Test func aggregate() throws {
        let e = try parser.parse("count(malefics in 8) >= 2")
        guard case .fact(let f) = e else { Issue.record("expected fact"); return }
        #expect(f is AggregateFact)
    }

    @Test func friendlyEnemyNeutralSignFacts() throws {
        let friendly = try parser.parse("jupiter in friendly")
        guard case .fact(let friendlyFact) = friendly else { Issue.record("expected friendly fact"); return }
        #expect(friendlyFact is SignRelationshipFact)
        #expect(friendlyFact.description == "jupiter in friendly")

        let enemy = try parser.parse("venus in enemysign")
        guard case .fact(let enemyFact) = enemy else { Issue.record("expected enemy fact"); return }
        #expect(enemyFact is SignRelationshipFact)
        #expect(enemyFact.description == "venus in enemy")

        let neutral = try parser.parse("9th lord in neutral")
        guard case .fact(let neutralFact) = neutral else { Issue.record("expected neutral fact"); return }
        #expect(neutralFact is SignRelationshipFact)
        #expect(neutralFact.description == "lordof9 in neutral")
    }

    @Test func naturalFriendshipTable() {
        #expect(VedicPlanetAttributes.naturalRelationship(of: .jupiter, to: .sun) == .friend)
        #expect(VedicPlanetAttributes.naturalRelationship(of: .jupiter, to: .venus) == .enemy)
        #expect(VedicPlanetAttributes.naturalRelationship(of: .jupiter, to: .saturn) == .neutral)
        #expect(VedicPlanetAttributes.naturalRelationship(of: .jupiter, to: .jupiter) == nil)
        #expect(VedicPlanetAttributes.signRelationship(of: .jupiter, in: .aries) == .friend)
        #expect(VedicPlanetAttributes.signRelationship(of: .jupiter, in: .taurus) == .enemy)
        #expect(VedicPlanetAttributes.signRelationship(of: .jupiter, in: .aquarius) == .neutral)
        #expect(VedicPlanetAttributes.signRelationship(of: .rahu, in: .aries) == nil)
    }

    @Test func targetListsAndHouseSetsExpandLikeCanonicalQueries() throws {
        let list = try parser.parse("mercury in [1, 4, 5, 7, 9, 10]")
        let explicit = try parser.parse("(mercury in 1 or mercury in 4 or mercury in 5 or mercury in 7 or mercury in 9 or mercury in 10)")
        #expect(list.description == explicit.description)

        let set = try parser.parse("mercury in kendraOrTrikona")
        #expect(set.description == explicit.description)

        let relationList = try parser.parse("jupiter aspects [moon, lagna]")
        let relationExplicit = try parser.parse("(jupiter aspects moon or jupiter aspects lagna)")
        #expect(relationList.description == relationExplicit.description)
    }

    @Test func subjectListQuantifiersExpandWithPairSemantics() throws {
        let none = try parser.parse("none([mars, saturn] afflicts [9th lord, 10th lord])")
        let explicit = try parser.parse("not ((mars afflicts 9th lord or mars afflicts 10th lord) or (saturn afflicts 9th lord or saturn afflicts 10th lord))")
        #expect(none.description == explicit.description)

        let all = try parser.parse("all([9th lord, 10th lord] in kendra)")
        let allExplicit = try parser.parse("((9th lord in 1 or 9th lord in 4 or 9th lord in 7 or 9th lord in 10) and (10th lord in 1 or 10th lord in 4 or 10th lord in 7 or 10th lord in 10))")
        #expect(all.description == allExplicit.description)

        let implicitAll = try parser.parse("[9th lord, 10th lord] in kendraOrTrikona")
        let explicitAll = try parser.parse("all([9th lord, 10th lord] in kendraOrTrikona)")
        #expect(implicitAll.description == explicitAll.description)

        let implicitNone = try parser.parse("[mars, saturn, rahu, ketu] not afflicts [9th lord, 10th lord]")
        let explicitNone = try parser.parse("none([mars, saturn, rahu, ketu] afflicts [9th lord, 10th lord])")
        #expect(implicitNone.description == explicitNone.description)

        let implicitNotState = try parser.parse("[9th lord, 10th lord] is not debilitated")
        let explicitNotState = try parser.parse("all([9th lord, 10th lord] is not debilitated)")
        #expect(implicitNotState.description == explicitNotState.description)
    }

    @Test func macrosScopeAliasesAndNaturalNegationExpand() throws {
        let exchange = try parser.parse("9th lord exchanges 10th lord")
        let exchangeExplicit = try parser.parse("(10th lord is signlordof 9th lord and 9th lord is signlordof 10th lord)")
        #expect(exchange.description == exchangeExplicit.description)

        let mutual = try parser.parse("9th lord mutual aspects 10th lord")
        let mutualExplicit = try parser.parse("(9th lord aspects 10th lord and 10th lord aspects 9th lord)")
        #expect(mutual.description == mutualExplicit.description)

        let dignified = try parser.parse("9th lord dignified")
        let dignifiedExplicit = try parser.parse("(9th lord is exalted or 9th lord in own or 9th lord in moolatrikona or 9th lord in friendly)")
        #expect(dignified.description == dignifiedExplicit.description)

        let scoped = try parser.parse("in navamsa { 9th lord is not debilitated and 10th lord is not debilitated }")
        let scopedExplicit = try parser.parse("(not in navamsa 9th lord is debilitated and not in navamsa 10th lord is debilitated)")
        #expect(scoped.description == scopedExplicit.description)

        let scopedExpanded = try (parser as QueryExpansionProviding).parseExpanded("in navamsa { 9th lord is not debilitated and 10th lord is not debilitated }")
        #expect(scopedExpanded.expandedQuery == "in navamsa { not 9th lord is debilitated and not 10th lord is debilitated }")
        #expect(scopedExpanded.canonicalQuery == "(not in navamsa 9th lord is debilitated and not in navamsa 10th lord is debilitated)")

        let notInList = try (parser as QueryExpansionProviding).parseExpanded("moon is not in [6, 8, 12]")
        #expect(notInList.expandedQuery == "not (moon in 6 or moon in 8 or moon in 12)")
    }

    @Test func expansionProvenanceAndDescriptors() throws {
        let expanded = try (parser as QueryExpansionProviding).parseExpanded("neither [9th lord, 10th lord] is afflicted")
        #expect(expanded.expandedQuery == "not ((mars afflicts 9th lord or mars afflicts 10th lord) or (saturn afflicts 9th lord or saturn afflicts 10th lord) or (rahu afflicts 9th lord or rahu afflicts 10th lord) or (ketu afflicts 9th lord or ketu afflicts 10th lord))")
        #expect(expanded.postFilterDescriptors.isEmpty)
        #expect(!expanded.expansionSteps.isEmpty)

        let unless = try (parser as QueryExpansionProviding).parseExpanded("neither [9th lord, 10th lord] is afflicted unless the malefic owns a friendly house")
        #expect(unless.postFilterDescriptors.count == 1)
        #expect(unless.expansionNotes.contains { $0.contains("descriptor-only") })
    }

    @Test func strictSugarFailures() {
        #expect(throws: QuerySugarError.self) {
            _ = try (parser as QueryExpansionProviding).parseExpanded("neither planet is afflicted")
        }
        #expect(throws: QuerySugarError.self) {
            _ = try (parser as QueryExpansionProviding).parseExpanded("moon in []")
        }
        #expect(throws: QuerySugarError.self) {
            _ = try (parser as QueryExpansionProviding).parseExpanded("[mars, saturn]")
        }
        #expect(throws: QuerySugarError.self) {
            _ = try (parser as QueryExpansionProviding).parseExpanded("[mars, saturn] not")
        }
        #expect(throws: QuerySugarError.self) {
            _ = try (parser as QueryExpansionProviding).parseExpanded("[mars, saturn] not afflicts [9th lord, 10th lord")
        }
        #expect(throws: QuerySugarError.self) {
            _ = try (parser as QueryExpansionProviding).parseExpanded("neither [9th lord, 10th lord] is afflicted unless the malefic owns a lucky house")
        }
    }

    @Test func sugarDomainCollisionsFailFast() {
        var signCollision = SearchLexicon.shared
        signCollision.registerSign("kendra", .aries)
        let signCollisionParser = PegexQueryParser(lexicon: signCollision)
        #expect(throws: QuerySugarError.self) {
            _ = try (signCollisionParser as QueryExpansionProviding).parseExpanded("moon in kendra")
        }
        #expect(throws: QuerySugarError.self) {
            _ = try (signCollisionParser as QueryExpansionProviding).parseExpanded("moon in [kendra]")
        }

        var phraseCollision = SearchLexicon.shared
        phraseCollision.registerSign("sign lord of", .aries)
        let phraseCollisionParser = PegexQueryParser(lexicon: phraseCollision)
        #expect(throws: QuerySugarError.self) {
            _ = try (phraseCollisionParser as QueryExpansionProviding).parseExpanded("sign lord of 10th in cancer")
        }
    }

    @Test func aliasBoundariesAndCanonicalQueryRemainStable() throws {
        let canonical = try (parser as QueryExpansionProviding).parseExpanded("moon in aries")
        #expect(canonical.originalQuery == "moon in aries")
        #expect(canonical.expandedQuery == "moon in aries")
        #expect(canonical.expansionSteps.isEmpty)

        let boundary = try QuerySugarExpander().expand("mysign lord ofalias in cancer")
        #expect(boundary.expandedQuery == "mysign lord ofalias in cancer")
        #expect(boundary.expansionSteps.isEmpty)
    }

    @Test func customLexiconWorksInsideSugar() throws {
        var lexicon = SearchLexicon.shared
        lexicon.registerSign("mesha", .aries)
        lexicon.registerSign("rishabha", .taurus)
        lexicon.registerBody("sani", .saturn)
        lexicon.registerHouse("career", 10)
        lexicon.registerDivision("d9custom", .navamsa)

        var sugar = QuerySugarLexicon.default
        sugar.registerHouseSet("dharmasthana", [1, 5, 9])
        sugar.registerPhraseAlias("sign ruler of", "signlordof")

        let custom = PegexQueryParser(lexicon: lexicon, sugarLexicon: sugar)
        let customList = try custom.parse("moon in [mesha, rishabha]").description
        let customListExplicit = try custom.parse("(moon in aries or moon in taurus)").description
        #expect(customList == customListExplicit)

        #expect(try custom.parse("none([sani, mars] afflicts 10th lord)").description.contains("saturn afflicts"))

        let customScope = try custom.parse("in d9custom { 9th lord is not debilitated }").description
        let customScopeExplicit = try custom.parse("not in d9custom 9th lord is debilitated").description
        #expect(customScope == customScopeExplicit)

        let customHouse = try custom.parse("career lord in cancer").description
        let customHouseExplicit = try custom.parse("10th lord in cancer").description
        #expect(customHouse == customHouseExplicit)

        let customSet = try custom.parse("moon in dharmasthana").description
        let customSetExplicit = try custom.parse("(moon in 1 or moon in 5 or moon in 9)").description
        #expect(customSet == customSetExplicit)

        let customPhrase = try custom.parse("sign ruler of 10th in cancer").description
        let customPhraseExplicit = try custom.parse("signlordof 10th in cancer").description
        #expect(customPhrase == customPhraseExplicit)
    }

    @Test func didYouMean() {
        #expect(throws: (any Error).self) {
            _ = try parser.parse("xyzzy in aries")  // unknown planet
        }
    }
}
