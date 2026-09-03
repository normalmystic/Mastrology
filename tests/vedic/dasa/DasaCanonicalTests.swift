import Testing
@testable import Mastrology

@Suite("Canonical dasa manifest")
struct CanonicalDasaManifestTests {
    private func intLord(_ lord: DasaLordValue) -> Int? {
        Int(lord.wireValue)
    }

    private func wireLord(_ lord: DasaLordValue?) -> String? {
        lord?.wireValue
    }

    @Test("Supported dasa ids mirror supported dasa manifest")
    func supportedDasaIdsMirrorManifest() throws {
        #expect(DasaSystem.supportedDasaIds == DasaId.native)
    }

    @Test("Virtual and alias dasas are first-class selectable entries")
    func virtualDasasAreSelectableEntries() throws {
        let h = generatedHoroscope(moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let variantIds: [DasaId] = [
            .rasiBhukthiVimsottari, .pindaAayu, .nisargaAayu,
            .amsaAayu, .mudda, .varshaVimsottari, .varshaNarayana,
        ]
        for id in variantIds {
            let timeline = try DasaSystem().timeline(for: h, id: id)
            #expect(timeline.id == id, "Expected exact routed timeline for \(id)")
        }

        #expect(try DasaSystem().timeline(for: h, id: .narayana).metadata.calculationPath == "rasi/narayana")
    }

    @Test("Supported ids use native calculation identifiers only")
    func nativeCalculationPaths() throws {
        for id in DasaSystem.supportedDasaIds {
            #expect(!id.wireId.contains("legacy-wire"))
            #expect(!id.wireId.contains(".py"))
        }
    }

    @Test("Router executes native Vimsottari natively")
    func routerExecutesNativeVimsottari() throws {
        let router = DasaSystem()
        let h = generatedHoroscope(moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))

        let timeline = try router.timeline(for: h, id: .vimsottari)
        #expect(timeline.id == .vimsottari)
        #expect(!timeline.entries.isEmpty)
        #expect(timeline.entries.first?.lords.count == 2)
        let first = timeline.entries.first
        #expect(first?.level == VedicCalculationOptions.DasaCalcOptions.DasaDepth.antara.rawValue)
        #expect(first?.sourceStart != nil)
        #expect((first?.durationYears ?? 0) > 0)

        #expect(try !VedicChart(h).dasa(.vimsottari).entries.isEmpty)
 // Narayana now has a native JHora rasi-wave calculation and returns a timeline.
        #expect(try !VedicChart(h).dasa(.narayana).entries.isEmpty)
    }

    @Test("Dasa options are passed to native execution")
    func dasaOptionsArePassedToNativeExecution() throws {
        let context = VedicContext()
        context.options.Dasa.depth = .maha
        let h = generatedHoroscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: context
        )

        let timeline = try DasaSystem().timeline(for: h, id: .vimsottari)
        #expect(!timeline.entries.isEmpty)
        #expect(timeline.entries.allSatisfy { $0.level == VedicCalculationOptions.DasaCalcOptions.DasaDepth.maha.rawValue })
        #expect(timeline.entries.allSatisfy { $0.lords.count == 1 })
    }

    @Test("Native Vimsottari supports deeper levels and option variants")
    func nativeVimsottariSupportsDeeperLevelsAndOptionVariants() throws {
        let context = VedicContext()
        context.options.Dasa.depth = .pratyantara
        context.options.Dasa.antardhasaOption = .nextBackward
        context.options.Dasa.useTribhagiVariation = true
        context.options.Dasa.dhasaStartingBody = .lagna
        context.options.Dasa.starPositionFromMoon = .kshema
        let h = generatedHoroscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: context
        )

        let timeline = try DasaSystem().timeline(for: h, id: .vimsottari)
        #expect(!timeline.entries.isEmpty)
        #expect(timeline.entries.allSatisfy { $0.level == VedicCalculationOptions.DasaCalcOptions.DasaDepth.pratyantara.rawValue })
        #expect(timeline.entries.allSatisfy { $0.lords.count == 3 })
    }

    @Test("Native Vimsottari supports rasi bhukthi and divisional seed options")
    func nativeVimsottariSupportsRasiBhukthiAndDivisionalSeedOptions() throws {
        let context = VedicContext()
        context.options.Dasa.depth = .antara
        context.options.Dasa.useRasiBhukthiVariation = true
        context.options.Dasa.divisionalChart = .navamsa
        let h = generatedHoroscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: context
        )

        let timeline = try DasaSystem().timeline(for: h, id: .rasiBhukthiVimsottari)
        #expect(!timeline.entries.isEmpty)
        #expect(timeline.entries.allSatisfy { $0.level == VedicCalculationOptions.DasaCalcOptions.DasaDepth.antara.rawValue })
        #expect(timeline.entries.allSatisfy { $0.lords.count == 2 })
        #expect(timeline.entries.prefix(12).map { wireLord($0.lords.first) } == Array(repeating: wireLord(timeline.entries.first?.lords.first), count: 12))
        let firstRasi = timeline.entries.first.flatMap { intLord($0.lords[1]) } ?? 0
        #expect(timeline.entries.prefix(12).compactMap { intLord($0.lords[1]) } == (0..<12).map { (firstRasi + $0) % 12 })
    }

    @Test("Native seed-list graha dasas execute through shared calculation helper")
    func nativeSeedListGrahaDasasExecute() throws {
        let context = VedicContext()
        context.options.Dasa.depth = .pratyantara
        context.options.Dasa.antardhasaOption = .previousBackward
        context.options.Dasa.useTribhagiVariation = true
        context.options.Dasa.dhasaStartingBody = .lagna
        let h = generatedHoroscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: context
        )
        let ids: [DasaId] = [
            .ashtottari, .yogini, .shodashottari, .dwadashottari,
            .dwisatpathi, .panchottari, .satabdika,
            .chaturaaseetiSama, .shashtisama, .shattrimsaSama,
        ]

        for id in ids {
            let timeline = try DasaSystem().timeline(for: h, id: id)
            #expect(timeline.id == id)
            #expect(!timeline.entries.isEmpty)
            #expect(timeline.entries.allSatisfy { $0.level == VedicCalculationOptions.DasaCalcOptions.DasaDepth.pratyantara.rawValue })
            #expect(timeline.entries.allSatisfy { $0.lords.count == 3 })
        }
    }

    @Test("Native element-seeded graha dasas execute")
    func nativeElementSeededGrahaDasasExecute() throws {
        let context = VedicContext()
        context.options.Dasa.depth = .pratyantara
        context.options.Dasa.antardhasaOption = .nextForward
        context.options.Dasa.useTribhagiVariation = true
        context.options.Dasa.tithiIndex = 2
        let h = generatedHoroscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: context
        )
        let ids: [DasaId] = [.yogaVimsottari, .tithiAshtottari, .tithiYogini, .karanaChaturaaseethiSama]

        for id in ids {
            let timeline = try DasaSystem().timeline(for: h, id: id)
            #expect(timeline.id == id)
            #expect(!timeline.entries.isEmpty)
            #expect(timeline.entries.allSatisfy { $0.level == VedicCalculationOptions.DasaCalcOptions.DasaDepth.pratyantara.rawValue })
            #expect(timeline.entries.allSatisfy { $0.lords.count == 3 })
        }
    }

    @Test("Native Naisargika graha dasa executes with house-selected bhukthis")
    func nativeNaisargikaDasaExecutes() throws {
        let context = VedicContext()
        context.options.Dasa.depth = .antara
        let h = generatedHoroscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: context
        )

        let timeline = try DasaSystem().timeline(for: h, id: .naisargika)
        #expect(timeline.id == .naisargika)
        #expect(!timeline.entries.isEmpty)
        let mahaLords = Set(timeline.entries.compactMap { wireLord($0.lords.first) })
        #expect(mahaLords.contains("6"))
        #expect(mahaLords.contains("L"))
    }

    @Test("Native Saptharishi Nakshathra dasa executes over nakshatra lords")
    func nativeSaptharishiDasaExecutes() throws {
        let context = VedicContext()
        context.options.Dasa.depth = .antara
        let h = generatedHoroscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: context
        )

        let timeline = try DasaSystem().timeline(for: h, id: .saptharishiNakshathra)
        #expect(timeline.id == .saptharishiNakshathra)
        #expect(!timeline.entries.isEmpty)
        let mahaLords = timeline.entries.compactMap { wireLord($0.lords.first) }
        #expect(Set(mahaLords).count == 10)
        #expect(timeline.entries.allSatisfy { ($0.lords.compactMap { intLord($0) }.allSatisfy { (0...26).contains($0) }) })
    }

    @Test("Native Tara dasa executes with proportional sub-periods")
    func nativeTaraDasaExecutes() throws {
        let context = VedicContext()
        context.options.Dasa.depth = .antara
        let h = generatedHoroscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: context
        )

        let timeline = try DasaSystem().timeline(for: h, id: .tara)
        #expect(timeline.id == .tara)
        #expect(!timeline.entries.isEmpty)
        #expect(timeline.entries.allSatisfy { ($0.lords.compactMap { intLord($0) }.allSatisfy { (0...8).contains($0) }) })
    }

    @Test("Native Buddhi Gathi dasa executes with chart-derived progression")
    func nativeBuddhiGathiDasaExecutes() throws {
        let context = VedicContext()
        context.options.Dasa.depth = .antara
        let h = generatedHoroscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: context
        )

        let timeline = try DasaSystem().timeline(for: h, id: .buddhiGathi)
        #expect(timeline.id == .buddhiGathi)
        #expect(!timeline.entries.isEmpty)
        #expect(timeline.entries.allSatisfy { ($0.lords.compactMap { intLord($0) }.allSatisfy { (0...8).contains($0) }) })
    }

    @Test("Native Ashtakavarga pinda dasa executes with pinda weights")
    func nativeAshtakavargaPindaDasaExecutes() throws {
        let context = VedicContext()
        context.options.Dasa.depth = .maha
        let h = generatedHoroscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: context
        )

        let timeline = try DasaSystem().timeline(for: h, id: .ashtakaVargaPinda)
        #expect(timeline.id == .ashtakaVargaPinda)
        #expect(!timeline.entries.isEmpty)
        #expect(timeline.entries.allSatisfy { ($0.lords.compactMap { intLord($0) }.allSatisfy { (0...6).contains($0) }) })
    }

    @Test("Ashtakavarga dasa rejects invalid option combinations")
    func ashtakavargaRejectsInvalidOptionCombinations() throws {
        let moment = Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace)

        func reason(for dasa: DasaId, _ configure: (inout VedicCalculationOptions.DasaCalcOptions) -> Void) -> String? {
            let context = VedicContext()
            configure(&context.options.Dasa)
            let h = generatedHoroscope(moment: moment, context: context)
            do {
                _ = try DasaSystem().timeline(for: h, id: dasa)
                return nil
            } catch {
                return "\(error)"
            }
        }

 // SAV_SIGN cannot use the planet-only FIXED_SUN_SATURN sequence.
        #expect(reason(for: .ashtakaVargaSign) { $0.ashtakavargaSequenceRule = .fixedSunSaturn } != nil)
 // PINDA_PLANET cannot use the sign-only ZODIACAL_ORDER sequence / LAGNA_SIGN start.
        #expect(reason(for: .ashtakaVargaPinda) { $0.ashtakavargaSequenceRule = .zodiacalOrder } != nil)
        #expect(reason(for: .ashtakaVargaPlanet) { $0.ashtakavargaStartRule = .lagnaSign } != nil)
 // USER_DEFINED_PLANET needs an in-range planet id (0...6).
        #expect(reason(for: .ashtakaVargaPinda) {
            $0.ashtakavargaStartRule = .userDefinedPlanet
            $0.ashtakavargaUserDefinedFirst = 9
        } != nil)
 // The shipped defaults stay valid for every method.
        #expect(reason(for: .ashtakaVargaSign) { _ in } == nil)
        #expect(reason(for: .ashtakaVargaPinda) { _ in } == nil)
    }

    @Test("Native Kaala dasa executes with two-phase weighted cycles")
    func nativeKaalaDasaExecutes() throws {
        let context = VedicContext()
        context.options.Dasa.depth = .maha
        let h = generatedHoroscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: context
        )

        let timeline = try DasaSystem().timeline(for: h, id: .kaala)
        #expect(timeline.id == .kaala)
        #expect(timeline.entries.count == 18)
        #expect(timeline.entries.allSatisfy { ($0.lords.compactMap { intLord($0) }.allSatisfy { (0...8).contains($0) }) })
    }

    @Test("Native Aayu dasas execute while preserving source status")
    func nativeAayuDasasExecute() throws {
        let router = DasaSystem()
        let h = generatedHoroscope(moment: Moment(1979, 3, 9, 12, 55, 0, Places.defaultPlace))
        let ids: [DasaId] = [
            .aayu, .pindaAayu, .nisargaAayu, .amsaAayu,
        ]

        for id in ids {
            let timeline = try router.timeline(for: h, id: id)
            #expect(timeline.id == id)
            #expect(!timeline.entries.isEmpty)
            #expect(timeline.entries.allSatisfy { !$0.lords.isEmpty })
        }
    }

    @Test("Native DasaId coverage is explicit for every manifest id")
    func nativeDasaIdCoverageIsExplicitForEveryManifestId() throws {
        let nativeDasaIds: Set<DasaId> = [
            .vimsottari, .rasiBhukthiVimsottari, .ashtottari, .yogini,
            .shodashottari, .dwadashottari, .dwisatpathi, .panchottari,
            .satabdika, .chaturaaseetiSama, .shashtisama, .shattrimsaSama,
            .yogaVimsottari, .tithiAshtottari, .tithiYogini,
            .karanaChaturaaseethiSama, .naisargika,
            .saptharishiNakshathra, .tara, .buddhiGathi, .kaala,
            .aayu, .pindaAayu, .nisargaAayu, .amsaAayu,
            .karaka, .panchasvara, .rashmi,
            .mudda, .varshaVimsottari, .patyayini, .varshaNarayana,
            .naisargikaGrahaSP, .moola, .karakaKendradiGraha, .vimsottariAdvanced,
            .narayana, .lagnaKendraadhi, .karakaKendraadhi, .sudasa,
            .drig, .niryaana, .shoola, .chara, .mandooka, .navamsa,
            .narayanaSama, .nirayaanaShoola, .naisargikaRasi, .su,
            .trikona, .kalachakra, .chakra, .paryaaya, .lagnamsaka, .padhanadhamsa, .sthira,
            .taraLagna, .brahma, .varnada, .yogardha, .sandhya, .pachaka, .raashiyanka,
            .ashtakaVargaPlanet, .ashtakaVargaPinda, .ashtakaVargaSign,
            .chathurvidhaLagnaUtthara, .chathurvidhaKendraUtthara,
            .chathurvidhaTrikonaUtthara, .chathurvidhaDashaUtthara, .sudarsanaChakra,
        ]
        #expect(Set(DasaId.native) == nativeDasaIds)

 // Traditional engines are routable but not JHora golden, so
 // they live in `DasaId.addedNewly` (disjoint from `native`) and
 // `allCases` is the union of the two.
        let addedNewlyIds: Set<DasaId> = [
            .narayanaNew, .charaNew, .drigNew, .shoolaNew, .mandookaNew, .navamsaNew,
            .trikonaNew, .lagnaKendradiNew, .kalachakraNew, .sudarshanaChakraNew,
            .naisargikaGrahaNew,
        ]
        #expect(Set(DasaId.addedNewly) == addedNewlyIds)
        #expect(addedNewlyIds.isDisjoint(with: nativeDasaIds))
        #expect(Set(DasaId.allCases) == nativeDasaIds.union(addedNewlyIds))
    }

    @Test("Former rasi and chakra overlaps are native")
    func formerRasiAndChakraOverlapsAreNative() throws {
        for id in [DasaId.narayana, .kalachakra, .trikona] {
            #expect(DasaId.native.contains(id))
        }
        #expect(DasaId.native.contains(.sudarsanaChakra))
    }

    @Test("Sudarsana Chakra is reached through DasaSystem")
    func sudarsanaChakraIsReachedThroughDasaSystem() throws {
        let h = generatedHoroscope(moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let chart = VedicChart(h)

        let timeline = try chart.dasa(.sudarsanaChakra)
        #expect(timeline.id == .sudarsanaChakra)
        #expect(!timeline.entries.isEmpty)
        guard case .tuple = timeline.entries.first?.lords.first else {
            Issue.record("Expected tuple lords for Sudarsana Chakra")
            return
        }
    }

    @Test("Vedic report labels JHora behavior and native module")
    func reportLabelsJHoraBehavior() throws {
        let context = VedicContext()
        context.options.calcBehavior = .jhora
        context.options.Dasa.selectedDasa = .vimsottari
        let h = generatedHoroscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            context: context
        )

        var report = TextReport(title: "JHora")
        VedicDasaView(horoscope: h, display: DisplayContext()).append(to: &report)
        let rendered = report.rendered()

        #expect(rendered.contains("## Dasa (vimsottari)"))
        #expect(rendered.contains("Options: depth=2"))
        #expect(rendered.contains("Calculation: graha/vimsottari"))
        #expect(!rendered.contains("not been translated yet"))
    }

    @Test("Traditional behavior keeps existing Vimsottari report path")
    func traditionalBehaviorKeepsExistingReportPath() throws {
        let context = VedicContext()
        context.options.calcBehavior = .traditional
        context.options.Dasa.selectedDasa = .ashtottari
        let h = Horoscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            ctx: context
        )

        var report = TextReport(title: "Traditional")
        VedicDasaView(horoscope: h, display: DisplayContext()).append(to: &report)
        let rendered = report.rendered()

        #expect(rendered.contains("## Vimsottari Dasa"))
        #expect(!rendered.contains("## Dasa ("))
    }

    @Test("Settings parity is locked to JHora defaults")
    func settingsParityIsLockedToJHoraDefaults() throws {
        let context = VedicContext()
        #expect(context.options.ayanamsaType == .lahiri)
        #expect(context.options.bodies.lunarNodesPositionType == .True)
        #expect(VedicCalculationOptions.DasaCalcOptions().yearDuration == .jhoraDefault)
    }

    @Test("Native rasi chart emits JHora row shape")
    func nativeRasiChartEmitsJHoraRowShape() throws {
        let h = generatedHoroscope(moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let rows = try RasiDasaChart.rows(from: h)

        #expect(rows.map(\.id) == ["L", "0", "1", "2", "3", "4", "5", "6", "7", "8"])
        #expect(rows.allSatisfy { (1...12).contains($0.signNumber) })
        #expect(rows.allSatisfy { $0.longitudeInSign >= 0.0 && $0.longitudeInSign < 30.0 })
    }

    @Test("Native rasi chart projects typed varga charts")
    func nativeRasiChartProjectsTypedVargaCharts() throws {
        let h = generatedHoroscope(moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let navamsa = try RasiDasaChart.rows(from: h, chart: .navamsa)
        let nadiamsa = try RasiDasaChart.rows(from: h, chart: .nadiamsaCKN)

        #expect(navamsa.map(\.id) == ["L", "0", "1", "2", "3", "4", "5", "6", "7", "8"])
        #expect(nadiamsa.map(\.id) == navamsa.map(\.id))
        #expect(navamsa.allSatisfy { (1...12).contains($0.signNumber) })
        #expect(nadiamsa.allSatisfy { (1...12).contains($0.signNumber) })
    }

    @Test("Native year duration resolver exposes JHora duration modes")
    func nativeYearDurationResolverExposesJHoraDurationModes() throws {
        let context = VedicContext()
        let moment = Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace)

        #expect(abs(DasaYearDuration.days(for: .meanSiderealYear, at: moment, context: context) - 365.256364) < 0.000001)
        #expect(abs(DasaYearDuration.days(for: .meanTropicalYear, at: moment, context: context) - 365.242190) < 0.000001)
        #expect(abs(DasaYearDuration.days(for: .meanLunarYear, at: moment, context: context) - 354.36707) < 0.000001)
        #expect(abs(DasaYearDuration.days(for: .gregorianYear, at: moment, context: context) - 365.2425) < 0.000001)
    }

    @Test("Native next solar date and retrograde helpers are available")
    func nativeSolarDateAndRetrogradeHelpersAreAvailable() throws {
        let context = VedicContext()
        let moment = Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace)
        let jd = context.siderealEphemeris.julianDayUT(moment)

        let same = JHoraSolarAndRetrograde.nextSolarDate(jdAtBirth: jd, place: moment.place, context: context)
        let nextYear = JHoraSolarAndRetrograde.nextSolarDate(
            jdAtBirth: jd,
            place: moment.place,
            context: context,
            years: 2,
            useSidereal: true
        )
        #expect(abs(same - jd) < 0.000001)
        #expect(nextYear - jd > 360.0 && nextYear - jd < 370.0)

        let retrograde = JHoraSolarAndRetrograde.planetsInRetrograde(
            jd: jd,
            place: moment.place,
            ephemeris: context.siderealEphemeris
        )
        #expect(retrograde.allSatisfy { [.mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu].contains($0) })

        let rows = try RasiDasaChart.rows(from: generatedHoroscope(moment: moment))
        let heuristic = JHoraSolarAndRetrograde.heuristicRetrogradePlanets(from: rows)
        #expect(heuristic.allSatisfy { [.mars, .mercury, .jupiter, .venus, .saturn].contains($0) })
    }

    @Test("Native row-based house helpers are available")
    func nativeRowBasedHouseHelpersAreAvailable() throws {
        let h = generatedHoroscope(moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let rows = try RasiDasaChart.rows(from: h)

        let karakas = FindStronger_JHora.charaKarakas(from: rows)
        #expect(karakas.count == 9)
        #expect(Set(karakas).isSuperset(of: [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu]))

        #expect(FindStronger_JHora.houseOwner(from: rows, sign: 1) == .mars)
        #expect((1...12).contains(FindStronger_JHora.strongerRasi(from: rows, 1, 7)))
        #expect([GrahaId.saturn, .rahu].contains(FindStronger_JHora.houseOwner(from: rows, sign: 11)))
    }

    @Test("Ashtakavarga exposes prastara matrix")
    func ashtakavargaExposesPrastaraMatrix() throws {
        let h = generatedHoroscope(moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let prastara = try VedicChart(h).ashtakavarga().prastara(of: .sun)
        #expect(prastara.count == Ashtakavarga.bodies.count)
        #expect(prastara.asMatrix.allSatisfy { $0.count == 12 })
    }

    @Test("Native seed resolver supports JHora chart elements")
    func nativeSeedResolverSupportsJHoraChartElements() throws {
        let h = generatedHoroscope(moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))

        let moon = try JHoraSeedResolver.chartElementLongitude(in: h, startingBody: .moon)
        let lagna = try JHoraSeedResolver.chartElementLongitude(in: h, startingBody: .lagna)
        let maandi = try JHoraSeedResolver.chartElementLongitude(in: h, startingBody: .maandi)
        let gulika = try JHoraSeedResolver.chartElementLongitude(in: h, startingBody: .gulika)
        let trisphuta = try JHoraSeedResolver.chartElementLongitude(in: h, startingBody: .trisphuta)
        let bhrigu = try JHoraSeedResolver.chartElementLongitude(in: h, startingBody: .bhriguBindu)
        let indu = try JHoraSeedResolver.chartElementLongitude(in: h, startingBody: .indu)
        let pranapada = try JHoraSeedResolver.chartElementLongitude(in: h, startingBody: .pranapada)

        let values = [moon, lagna, maandi, gulika, trisphuta, bhrigu, indu, pranapada].map(\.value)
        #expect(values.allSatisfy { $0 >= 0.0 && $0 < 360.0 })
    }

    @Test("JHora timeline exposes running dasa helpers")
    func runningDasaHelpers() throws {
        let h = generatedHoroscope(moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let timeline = try VedicChart(h).dasa(.vimsottari)
        guard let first = timeline.entries.first else {
            Issue.record("Expected Vimsottari timeline")
            return
        }
        let start = first.startOffset

        #expect(timeline.runningEntry(atOffsetYears: start + 0.001)?.startOffset == first.startOffset)
        #expect(try VedicChart(h).runningDasa(.vimsottari, at: h.moment.addDays(1)) != nil)
    }

    @Test("JHora dasa applicability checks expose conditional surface")
    func dasaApplicabilityChecks() throws {
        let h = generatedHoroscope(moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let actual = try VedicChart(h).applicableDasas()
        let supported: Set<DasaId> = [
            .ashtottari, .chaturaaseetiSama, .dwadashottari, .dwisatpathi,
            .panchottari, .satabdika, .shashtisama,
        ]
        #expect(Set(actual).isSubset(of: supported), "actual applicability: \(actual)")
        #expect(!actual.contains(.shattrimsaSama))
        #expect(!actual.contains(.shodashottari))
    }

    private func generatedHoroscope(
        moment: Moment,
        context: VedicContext = VedicContext()
    ) -> Horoscope {
        var horoscope = VedicCalc().generate(for: moment)
        horoscope.ctx = context
        return horoscope
    }
}
