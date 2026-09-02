//
// These are chart-coupled Vedic auxiliary points. The positioned points are
// generated as `CelestialBody` values; arudhas and varnadas are sign-only in the
// source, so they retain their sign metadata while using the sign cusp as a
// protocol-compatible coordinate.

import Foundation

public struct VedicSpecialBody: CelestialBody {
    public let code: Code
    public var name: String
    public var abbr: String
    public var otherInfo: String
    public var tropical: ZodiacCoordinate
    public var sidereal: ZodiacCoordinate

    public init(_ code: Code, tropical: Degree, sidereal: Degree, otherInfo: String = "") {
        let displayed = VedicSpecialBodyNames.displayed(code: code, with: DisplayContext())
        self.code = code
        self.name = displayed.name
        self.abbr = displayed.abbr
        self.otherInfo = otherInfo
        self.tropical = ZodiacCoordinate(code: code.rawValue, deg: tropical)
        self.sidereal = ZodiacCoordinate(code: code.rawValue, deg: sidereal)
    }

    public mutating func applyDisplay(with ctx: DisplayContext) {
        let displayed = VedicSpecialBodyNames.displayed(code: code, with: ctx)
        name = displayed.name
        abbr = displayed.abbr
    }

    public enum Category: String, Sendable {
        case upagraha
        case kalaVela
        case specialLagna
        case chandraLagna
        case sahama
        case sphuta
    }

    public enum Code: Hashable, CaseIterable, Sendable {
        public enum Upagraha: String, CaseIterable, Sendable {
            case dhooma = "upagrahaDhooma"
            case vyatipata = "upagrahaVyatipata"
            case parivesha = "upagrahaParivesha"
            case indrachapa = "upagrahaIndrachapa"
            case upakethu = "upagrahaUpakethu"
        }

        public enum KalaVela: String, CaseIterable, Sendable {
            case yamaghandam = "kalaYamaghandam"
            case arthaPraharaka = "kalaArthaPraharaka"
            case kala
            case mrityu = "kalaMrityu"
            case gulika = "kalaGulika"
            case maandi = "kalaMaandi"
        }

        public enum SpecialLagna: String, CaseIterable, Sendable {
            case shree = "shreeLagna"
            case indu = "induLagna"
            case pranapada = "pranapadaLagna"
            case bhriguBindu = "bhriguBinduLagna"
            case bhava = "bhavaLagna"
            case hora = "horaLagna"
            case ghati = "ghatiLagna"
            case vighati = "vighatiLagna"
        }

        public enum ChandraLagna: String, CaseIterable, Sendable {
            case ghati = "chandraLagnaGL"
            case hora = "chandraLagnaHL"
            case ayurBhava = "chandraAyurLagnaBL"
            case vighati = "chandraLagnaViL"
        }

        public enum Sahama: String, CaseIterable, Sendable {
            case punya = "sahamaPunya"
            case vidya = "sahamaVidya"
            case sastra = "sahamaSastra"
            case yasas = "sahamaYasas"
            case mitra = "sahamaMitra"
            case mahatmya = "sahamaMahatmya"
            case samartha = "sahamaSamartha"
            case bhratri = "sahamaBhratri"
            case gaurava = "sahamaGaurava"
            case pitri = "sahamaPitri"
            case rajya = "sahamaRajya"
            case matri = "sahamaMatri"
            case putra = "sahamaPutra"
            case jeeva = "sahamaJeeva"
            case karma = "sahamaKarma"
            case roga = "sahamaRoga"
            case kali = "sahamaKali"
            case bandhu = "sahamaBandhu"
            case mrityu = "sahamaMrityu"
            case paradesa = "sahamaParadesa"
            case artha = "sahamaArtha"
            case paradara = "sahamaParadara"
            case vanik = "sahamaVanik"
            case karyasiddhi = "sahamaKaryasiddhi"
            case vivaha = "sahamaVivaha"
            case santapa = "sahamaSantapa"
            case sraddha = "sahamaSraddha"
            case preeti = "sahamaPreeti"
            case jadya = "sahamaJadya"
            case vyapara = "sahamaVyapara"
            case satru = "sahamaSatru"
            case jalapatana = "sahamaJalapatana"
            case bandhana = "sahamaBandhana"
            case apamrityu = "sahamaApamrityu"
            case labha = "sahamaLabha"
        }

        public enum Sphuta: String, CaseIterable, Sendable {
            case tri = "sphutaTri"
            case chatur = "sphutaChatur"
            case pancha = "sphutaPancha"
            case prana = "sphutaPrana"
            case deha = "sphutaDeha"
            case mrityu = "sphutaMrityu"
            case sookshmaTri = "sphutaSookshmaTri"
            case beeja = "sphutaBeeja"
            case kshetra = "sphutaKshetra"
            case tithi = "sphutaTithi"
            case yoga = "sphutaYoga"
            case yogi = "sphutaYogi"
            case avayogi = "sphutaAvayogi"
            case rahuTithi = "sphutaRahuTithi"
            case kunda = "sphutaKunda"
        }

        case upagraha(Upagraha)
        case kalaVela(KalaVela)
        case specialLagna(SpecialLagna)
        case chandraLagna(ChandraLagna)
        case sahama(Sahama)
        case sphuta(Sphuta)

        public var rawValue: String {
            switch self {
            case .upagraha(let code): return code.rawValue
            case .kalaVela(let code): return code.rawValue
            case .specialLagna(let code): return code.rawValue
            case .chandraLagna(let code): return code.rawValue
            case .sahama(let code): return code.rawValue
            case .sphuta(let code): return code.rawValue
            }
        }

        public init?(rawValue: String) {
            if let code = Upagraha(rawValue: rawValue) { self = .upagraha(code); return }
            if let code = KalaVela(rawValue: rawValue) { self = .kalaVela(code); return }
            if let code = SpecialLagna(rawValue: rawValue) { self = .specialLagna(code); return }
            if let code = ChandraLagna(rawValue: rawValue) { self = .chandraLagna(code); return }
            if let code = Sahama(rawValue: rawValue) { self = .sahama(code); return }
            if let code = Sphuta(rawValue: rawValue) { self = .sphuta(code); return }
            return nil
        }

        public var category: Category {
            switch self {
            case .upagraha: return .upagraha
            case .kalaVela: return .kalaVela
            case .specialLagna: return .specialLagna
            case .chandraLagna: return .chandraLagna
            case .sahama: return .sahama
            case .sphuta: return .sphuta
            }
        }

        public static let generatedSpecials = SpecialLagna.allCases
        public static let generatedChandraLagnas = ChandraLagna.allCases
        public static let generatedUpagrahas: [Upagraha] = [.dhooma, .indrachapa, .parivesha, .vyatipata, .upakethu]
        public static let generatedKalaVelas: [KalaVela] = [.yamaghandam, .arthaPraharaka, .kala, .mrityu, .maandi, .gulika]
        public static let generatedSphutas = Sphuta.allCases

        public static let generatedAuxiliaryPositioned: [Code] =
            generatedSpecials.map(Code.specialLagna)
            + generatedChandraLagnas.map(Code.chandraLagna)
            + generatedUpagrahas.map(Code.upagraha)
            + generatedKalaVelas.map(Code.kalaVela)
            + generatedSphutas.map(Code.sphuta)

        public static let generatedSahamas = Sahama.allCases

        public static let allCases: [Code] =
            generatedAuxiliaryPositioned
            + generatedSahamas.map(Code.sahama)

    }
}

public struct VedicSignBody: CelestialBody {
    public let code: Code
    public var name: String
    public var abbr: String
    public var otherInfo: String
    public let sign: ZodiacSign.Name
    public let isSecondary: Bool
    public let relatedGraha: GrahaId?
    public let housesBetweenLagna: Int?
    public var tropical: ZodiacCoordinate
    public var sidereal: ZodiacCoordinate

    public init(
        _ code: Code,
        sign: ZodiacSign.Name,
        isSecondary: Bool = false,
        relatedGraha: GrahaId? = nil,
        housesBetweenLagna: Int? = nil,
        otherInfo: String = "",
        longitudeInSign: Double? = nil
    ) {
        let displayed = VedicSpecialBodyNames.displayed(code: code, with: DisplayContext())
        self.code = code
        self.name = displayed.name
        self.abbr = displayed.abbr
        self.sign = sign
        self.isSecondary = isSecondary
        self.relatedGraha = relatedGraha
        self.housesBetweenLagna = housesBetweenLagna
        self.otherInfo = otherInfo
        let baseLongitude = Double(sign.rawValue - 1) * 30.0
        let longitude = Degree(baseLongitude + (longitudeInSign ?? 0.0))
        self.tropical = ZodiacCoordinate(code: code.rawValue, deg: longitude)
        self.sidereal = ZodiacCoordinate(code: code.rawValue, deg: longitude)
    }

    public mutating func applyDisplay(with ctx: DisplayContext) {
        let displayed = VedicSpecialBodyNames.displayed(code: code, with: ctx)
        name = displayed.name
        abbr = displayed.abbr
    }

    public enum Category: String, Sendable {
        case bhavaArudha
        case grahaArudha
        case varnada
    }

    public enum Code: String, CaseIterable, Sendable {
        case bhavaArudhaAL
        case bhavaArudhaA2
        case bhavaArudhaA3
        case bhavaArudhaA4
        case bhavaArudhaA5
        case bhavaArudhaA6
        case bhavaArudhaA7
        case bhavaArudhaA8
        case bhavaArudhaA9
        case bhavaArudhaA10
        case bhavaArudhaA11
        case bhavaArudhaUL

        case grahaArudhaSun
        case grahaArudhaMoon
        case grahaArudhaMars
        case grahaArudhaMercury
        case grahaArudhaJupiter
        case grahaArudhaVenus
        case grahaArudhaSaturn
        case grahaArudhaRahu
        case grahaArudhaKethu

        case varnadaLagna
        case varnada2
        case varnada3
        case varnada4
        case varnada5
        case varnada6
        case varnada7
        case varnada8
        case varnada9
        case varnada10
        case varnada11
        case varnada12

        public var category: Category {
            switch self {
            case .bhavaArudhaAL, .bhavaArudhaA2, .bhavaArudhaA3, .bhavaArudhaA4, .bhavaArudhaA5,
                    .bhavaArudhaA6, .bhavaArudhaA7, .bhavaArudhaA8, .bhavaArudhaA9, .bhavaArudhaA10,
                    .bhavaArudhaA11, .bhavaArudhaUL:
                return .bhavaArudha
            case .grahaArudhaSun, .grahaArudhaMoon, .grahaArudhaMars, .grahaArudhaMercury,
                    .grahaArudhaJupiter, .grahaArudhaVenus, .grahaArudhaSaturn, .grahaArudhaRahu,
                    .grahaArudhaKethu:
                return .grahaArudha
            case .varnadaLagna, .varnada2, .varnada3, .varnada4, .varnada5, .varnada6,
                    .varnada7, .varnada8, .varnada9, .varnada10, .varnada11, .varnada12:
                return .varnada
            }
        }

    }
}

public enum VedicSpecialBodyGenerator {
    public static func populatePositioned(into h: inout Horoscope) {
        populateAuxiliaryPositioned(into: &h)
        populateSahamas(into: &h)
    }

    public static func populateAuxiliaryPositioned(into h: inout Horoscope) {
        for body in VedicSpecialBody.Code.generatedAuxiliaryPositioned.compactMap({ auxiliaryPositioned($0, in: h) }) {
            h.add(body)
        }
    }

    public static func populateSahamas(into h: inout Horoscope) {
        for body in VedicSpecialBody.Code.generatedSahamas.compactMap({ sahama($0, in: h) }) {
            h.add(body)
        }
    }

    private static func auxiliaryPositioned(_ code: VedicSpecialBody.Code, in h: Horoscope) -> VedicSpecialBody? {
        switch code {
        case .specialLagna(let code):
            return specialLagna(code, in: h)
        case .chandraLagna(let code):
            return chandraLagna(code, in: h)
        case .upagraha(let code):
            return upagraha(code, in: h)
        case .kalaVela(let code):
            return kalaVela(code, in: h)
        case .sphuta(let code):
            return sphuta(code, in: h)
        case .sahama:
            return nil
        }
    }

    private static func specialLagna(_ code: VedicSpecialBody.Code.SpecialLagna, in h: Horoscope) -> VedicSpecialBody? {
        calculatedBody(.specialLagna(code)) { tropical in
            guard let sun = degree(.sun, in: h, tropical: tropical),
                  let moon = degree(.moon, in: h, tropical: tropical),
                  let lagna = degree(.lagna, in: h, tropical: tropical)
            else { return nil }

            let istaGhati = calcIstaGhati(in: h)
            // BPHS: Bhava/Hora/Ghati/Vighati Lagnas use the Sun's longitude
            // *at sunrise*, not at birth time. The Sun moves ~1°/day, so using
            // the birth-time Sun introduces a ~3-4 arcminute error.
            let sunAtSunrise = sunAtSunrise(in: h, tropical: tropical)
            switch code {
            case .shree:
                let offset = moon.toNakshatra27Offset() / Nakshatra27.arcLength * 360.0
                return lagna.add(offset)
            case .indu:
                return induLagna(moon: moon, lagna: lagna)
            case .pranapada:
                return pranapada(from: sun, in: h)
            case .bhriguBindu:
                guard let moonBody = h.graha(.moon), let rahuBody = h.graha(.rahu) else { return nil }
                return tropical
                    ? BhriguBindu(moon: moonBody, rahu: rahuBody).tropical.longitude
                    : BhriguBindu(moon: moonBody, rahu: rahuBody).sidereal.longitude
            case .bhava:
                return sunAtSunrise.add(istaGhati * 30.0 / 5.0)
            case .hora:
                return sunAtSunrise.add(istaGhati * 30.0 / 2.5)
            case .ghati:
                return sunAtSunrise.add(istaGhati * 30.0)
            case .vighati:
                return sunAtSunrise.add(istaGhati * 30.0 * 4.0)
            }
        }
    }

    /// Sun's longitude at sunrise, per BPHS special Lagna formulas.
    private static func sunAtSunrise(in h: Horoscope, tropical: Bool) -> Degree {
        let sunTime = SunTime(moment: h.moment, context: h.ctx)
        let truncMoment = Moment.atLocalHour(sunTime.sunriseTruncated, on: h.moment)
        let ephemeris = tropical ? h.ctx.tropicalEphemeris : h.ctx.siderealEphemeris
        return ephemeris.position(for: .sun, at: truncMoment).longitude
    }

    private static func chandraLagna(_ code: VedicSpecialBody.Code.ChandraLagna, in h: Horoscope) -> VedicSpecialBody? {
        calculatedBody(.chandraLagna(code)) { tropical in
            guard let moon = degree(.moon, in: h, tropical: tropical) else { return nil }
            let navamsaSign = DivisionalChart.navamsa.sign(of: moon)
            let navamsaBase = Degree(Double(navamsaSign - 1) * 30.0)
            let base = navamsaBase.add(moon.value - moon.toZodiacSignBase())
            let istaGhati = calcIstaGhati(in: h)

            switch code {
            case .ghati:
                return base.add(istaGhati * 30.0)
            case .hora:
                return base.add(istaGhati * 30.0 / 2.5)
            case .ayurBhava:
                return base.add(istaGhati * 30.0 / 5.0)
            case .vighati:
                return base.add(istaGhati * 30.0 * 4.0)
            }
        }
    }

    private static func upagraha(_ code: VedicSpecialBody.Code.Upagraha, in h: Horoscope) -> VedicSpecialBody? {
        calculatedBody(.upagraha(code)) { tropical in
            guard let sun = degree(.sun, in: h, tropical: tropical) else { return nil }
            let dhuma = sun.add(133.0 + 20.0 / 60.0)
            let vyatipata = Degree(360.0 - dhuma.value)
            let parivesha = vyatipata.add(180.0)
            let indrachapa = Degree(360.0 - parivesha.value)
            let upaketu = sun.sub(30.0)

            switch code {
            case .dhooma: return dhuma
            case .vyatipata: return vyatipata
            case .parivesha: return parivesha
            case .indrachapa: return indrachapa
            case .upakethu: return upaketu
            }
        }
    }

    private static func kalaVela(_ code: VedicSpecialBody.Code.KalaVela, in h: Horoscope) -> VedicSpecialBody? {
        if calculationBehavior(in: h) == .jhora, let body = jhoraKalaVela(code, in: h) {
            return body
        }
        guard let moment = kalaVelaMoment(for: code, in: h) else { return nil }
        let tropical = Degree(pos: h.ctx.tropicalEphemeris.ascendant(at: moment))
        let sidereal = Degree(pos: h.ctx.siderealEphemeris.ascendant(at: moment))
        return VedicSpecialBody(.kalaVela(code), tropical: tropical, sidereal: sidereal)
    }

    private static func jhoraKalaVela(_ code: VedicSpecialBody.Code.KalaVela, in h: Horoscope) -> VedicSpecialBody? {
        guard let spec = jhoraUpagrahaSpec(for: code),
              let tropical = jhoraUpagrahaLongitude(spec, in: h, ephemeris: h.ctx.tropicalEphemeris, sidereal: false),
              let sidereal = jhoraUpagrahaLongitude(spec, in: h, ephemeris: h.ctx.siderealEphemeris, sidereal: true)
        else { return nil }
        return VedicSpecialBody(.kalaVela(code), tropical: tropical, sidereal: sidereal)
    }

    private struct JHoraUpagrahaSpec {
        let planetIndex: Int
        let useMiddle: Bool
    }

    private static func jhoraUpagrahaSpec(for code: VedicSpecialBody.Code.KalaVela) -> JHoraUpagrahaSpec? {
        switch code {
        case .kala:
            return JHoraUpagrahaSpec(planetIndex: 0, useMiddle: true)
        case .mrityu:
            return JHoraUpagrahaSpec(planetIndex: 2, useMiddle: true)
        case .arthaPraharaka:
            return JHoraUpagrahaSpec(planetIndex: 3, useMiddle: true)
        case .yamaghandam:
            return JHoraUpagrahaSpec(planetIndex: 4, useMiddle: true)
        case .gulika:
            return JHoraUpagrahaSpec(planetIndex: 6, useMiddle: false)
        case .maandi:
            return JHoraUpagrahaSpec(planetIndex: 6, useMiddle: true)
        }
    }

    private static func jhoraUpagrahaLongitude(
        _ spec: JHoraUpagrahaSpec,
        in h: Horoscope,
        ephemeris: any Ephemeris,
        sidereal: Bool
    ) -> Degree? {
        let moment = h.moment
        let base = moment.dateOnly
        let today = ephemeris.getDayTimings(at: base)
        let dayNumber = jhoraVedicWeekday(for: moment, sunrise: today.sunrise_localtime, ephemeris: ephemeris)

        var sunrise = truncatedToSecond(today.sunrise_localtime)
        var sunset = truncatedToSecond(today.sunset_localtime)
        var lords = jhoraDayRulers[dayNumber]
        let birthHour = moment.doubleValue

        if birthHour < sunrise {
            let previous = ephemeris.getDayTimings(at: base.addDays(-1))
            sunset = truncatedToSecond(previous.sunset_localtime)
            lords = jhoraNightRulers[dayNumber]
        }
        if birthHour > sunset {
            let tomorrow = ephemeris.getDayTimings(at: base.addDays(1))
            sunrise = truncatedToSecond(tomorrow.sunrise_localtime)
            lords = jhoraNightRulers[dayNumber]
        }

        guard let planetPart = lords.firstIndex(of: spec.planetIndex) else { return nil }
        let onePart = abs(sunset - sunrise) / 8.0
        var selectedHour = sunrise + Double(planetPart) * onePart
        if spec.useMiddle {
            selectedHour += onePart / 2.0
        }

        let realTimezoneSeconds = moment.place.timezone.secondsFromGMT(for: moment.date)
        let legacyTimezoneSeconds = Int(moment.place.timezone.toDouble() * 3_600.0)
        let selectedSeconds = Int(floor(selectedHour * 3_600.0)) + (realTimezoneSeconds - legacyTimezoneSeconds)
        let selectedMoment = Moment(moment.year, moment.month, moment.day, 0, 0, selectedSeconds, moment.place)
        return Degree(pos: ephemeris.ascendant(at: selectedMoment))
    }

    private static func jhoraVedicWeekday(for moment: Moment, sunrise: Double, ephemeris: any Ephemeris) -> Int {
        let localJD = ephemeris.julianDayLocal(moment)
        let civil = (ephemeris.weekday(forJulianDay: localJD).rawValue + 1) % 7
        return moment.doubleValue < sunrise ? (civil + 6) % 7 : civil
    }

    private static func truncatedToSecond(_ hour: Double) -> Double {
        floor(hour * 3_600.0) / 3_600.0
    }

    private static let jhoraDayRulers = [
        [0, 1, 2, 3, 4, 5, 6, -1],
        [1, 2, 3, 4, 5, 6, -1, 0],
        [2, 3, 4, 5, 6, -1, 0, 1],
        [3, 4, 5, 6, -1, 0, 1, 2],
        [4, 5, 6, -1, 0, 1, 2, 3],
        [5, 6, -1, 0, 1, 2, 3, 4],
        [6, -1, 0, 1, 2, 3, 4, 5],
    ]

    private static let jhoraNightRulers = [
        [4, 5, 6, -1, 0, 1, 2, 3],
        [5, 6, -1, 0, 1, 2, 3, 4],
        [6, -1, 0, 1, 2, 3, 4, 5],
        [0, 1, 2, 3, 4, 5, 6, -1],
        [1, 2, 3, 4, 5, 6, -1, 0],
        [2, 3, 4, 5, 6, -1, 0, 1],
        [3, 4, 5, 6, -1, 0, 1, 2],
    ]

    private static func sahama(_ code: VedicSpecialBody.Code.Sahama, in h: Horoscope) -> VedicSpecialBody? {
        calculatedBody(.sahama(code)) { tropical in
            sahamaDegree(code, in: h, tropical: tropical)
        }
    }

    private static func sphuta(_ code: VedicSpecialBody.Code.Sphuta, in h: Horoscope) -> VedicSpecialBody? {
        calculatedBody(.sphuta(code)) { tropical in
            guard let sun = degree(.sun, in: h, tropical: tropical),
                  let moon = degree(.moon, in: h, tropical: tropical),
                  let lagna = degree(.lagna, in: h, tropical: tropical),
                  let rahu = degree(.rahu, in: h, tropical: tropical),
                  let jupiter = degree(.jupiter, in: h, tropical: tropical),
                  let venus = degree(.venus, in: h, tropical: tropical),
                  let mars = degree(.mars, in: h, tropical: tropical),
                  let gulika = kalaVela(.gulika, in: h).map({ tropical ? $0.tropical.longitude : $0.sidereal.longitude })
            else { return nil }

            let tri = moon.add(lagna).add(gulika)
            let chatur = sun.add(tri)
            let pancha = rahu.add(chatur)
            let prana = Degree(lagna.value * 5.0 + gulika.value)
            let deha = Degree(moon.value * 8.0 + gulika.value)
            let mrityu = Degree(gulika.value * 7.0 + sun.value)
            let sookshmaTri = prana.add(deha).add(mrityu)
            let beeja = sun.add(jupiter).add(venus)
            let kshetra = moon.add(jupiter).add(mars)
            let tithi = moon.sub(sun)
            let yoga = moon.add(sun)
            let yogi = yoga.add(93.0 + 20.0 / 60.0)
            let avayogi = yogi.add(186.0 + 40.0 / 60.0)
            let rahuTithi = rahu.sub(sun)
            // Kunda (Prasna Marga): Lagna longitude × 81, mod 360
            let kunda = Degree(lagna.value * 81.0)

            switch code {
            case .tri: return tri
            case .chatur: return chatur
            case .pancha: return pancha
            case .prana: return prana
            case .deha: return deha
            case .mrityu: return mrityu
            case .sookshmaTri: return sookshmaTri
            case .beeja: return beeja
            case .kshetra: return kshetra
            case .tithi: return tithi
            case .yoga: return yoga
            case .yogi: return yogi
            case .avayogi: return avayogi
            case .rahuTithi: return rahuTithi
            case .kunda: return kunda
            }
        }
    }

    private static func calculatedBody(
        _ code: VedicSpecialBody.Code,
        calculate: (Bool) -> Degree?
    ) -> VedicSpecialBody? {
        guard let tropical = calculate(true),
              let sidereal = calculate(false)
        else { return nil }
        return VedicSpecialBody(code, tropical: tropical, sidereal: sidereal)
    }

    private static func degree(_ graha: GrahaId, in h: Horoscope, tropical: Bool) -> Degree? {
        guard let body = h.graha(graha) else { return nil }
        return tropical ? body.tropical.longitude : body.sidereal.longitude
    }

    private static func pranapada(from sun: Degree, in h: Horoscope) -> Degree {
        let sunTime = SunTime(moment: h.moment, context: h.ctx)
        var offset = h.moment.doubleValue - sunTime.sunrise
        if offset < 0 { offset += 24.0 }
        offset *= 60.0 * 60.0 / 6.0

        switch sun.toZodiacSignNumber() % 3 {
        case 1:
            return sun.add(offset)
        case 2:
            return sun.add(offset + 8.0 * 30.0)
        default:
            return sun.add(offset + 4.0 * 30.0)
        }
    }

    private static func induLagna(moon: Degree, lagna: Degree) -> Degree? {
        let moonSign = moon.toZodiacSignCode()
        let lagnaSign = lagna.toZodiacSignCode()
        let ninthLordFromMoon = VedicLookup.SimpleLordOfZodiacHouse(add(moonSign, 9))
        let ninthLordFromLagna = VedicLookup.SimpleLordOfZodiacHouse(add(lagnaSign, 9))
        guard let raysFromMoon = induRayCount(for: ninthLordFromMoon),
              let raysFromLagna = induRayCount(for: ninthLordFromLagna)
        else { return nil }

        let raySum = (raysFromMoon + raysFromLagna) % 12
        let signsFromMoon = raySum == 0 ? 12 : raySum
        let induSign = add(moonSign, signsFromMoon)
        let moonOffset = moon.value - moon.toZodiacSignBase()
        return Degree(Double(induSign.rawValue - 1) * 30.0 + moonOffset)
    }

    private static func induRayCount(for graha: GrahaId) -> Int? {
        switch graha {
        case .sun: return 30
        case .moon: return 16
        case .mars: return 6
        case .mercury: return 8
        case .jupiter: return 10
        case .venus: return 12
        case .saturn: return 1
        default: return nil
        }
    }

    private static func calcIstaGhati(in h: Horoscope) -> Double {
        let sunTime = SunTime(moment: h.moment, context: h.ctx)
        return FixNumber.withinRange_ExcludeUpper(
            h.moment.doubleValue - sunTime.sunriseTruncated,
            lower: 0.0,
            upper: 24.0
        ) * 2.5
    }

    private static func kalaVelaMoment(for code: VedicSpecialBody.Code.KalaVela, in h: Horoscope) -> Moment? {
        let kaalam = Kaalam(moment: h.moment, context: h.ctx)
        let slots = kaalam.getKalaSlots()
        let periods = kaalam.divisions.isDayTime() ? slots.daySlots : slots.nightSlots
        let options = (h.ctx.calcOptions as? VedicCalculationOptions)?.Upagraha
            ?? VedicCalculationOptions.UpagrahaCalcOptions()

        switch code {
        case .kala:
            return select(periods[.sun], using: options.UpagrahaType)
        case .mrityu:
            return select(periods[.mars], using: options.UpagrahaType)
        case .arthaPraharaka:
            return select(periods[.mercury], using: options.UpagrahaType)
        case .yamaghandam:
            return select(periods[.jupiter], using: options.UpagrahaType)
        case .maandi:
            return selectSaturnUpagraha(periods, using: options.MaandiType)
        case .gulika:
            return selectSaturnUpagraha(periods, using: options.GulikaType)
        }
    }

    private static func calculationBehavior(in h: Horoscope) -> VedicCalculationOptions.CalculationBehavior {
        (h.ctx.calcOptions as? VedicCalculationOptions)?.calcBehavior ?? .traditional
    }

    private static func select(
        _ period: DayPeriod?,
        using type: VedicCalculationOptions.EUpagrahaType
    ) -> Moment? {
        guard let period else { return nil }
        switch type {
        case .Begin: return period.start
        case .Mid: return period.mid
        case .End: return period.end
        }
    }

    private static func selectSaturnUpagraha(
        _ periods: DayPeriodCollection,
        using type: VedicCalculationOptions.EMaandiType
    ) -> Moment? {
        switch type {
        case .SaturnBegin:
            return periods[.saturn]?.start
        case .SaturnMid:
            return periods[.saturn]?.mid
        case .SaturnEnd:
            return periods[.saturn]?.end
        case .LordlessBegin:
            return periods[.unknown]?.start
        case .LordlessMid:
            return periods[.unknown]?.mid
        case .LordlessEnd:
            return periods[.unknown]?.end
        }
    }

    private static func sahamaDegree(_ code: VedicSpecialBody.Code.Sahama, in h: Horoscope, tropical: Bool) -> Degree? {
        let sunTime = SunTime(moment: h.moment, context: h.ctx)
        let isDay = sunTime.isDayTime()
        guard let lagna = degree(.lagna, in: h, tropical: tropical),
              let lagnaSign = sign(of: .lagna, in: h, tropical: tropical),
              let sunSign = sign(of: .sun, in: h, tropical: tropical),
              let moonSign = sign(of: .moon, in: h, tropical: tropical)
        else { return nil }

        let lagnaBase = Degree(lagna.toZodiacSignBase())
        let punya = calculateDayNightSensitive(.graha(.moon), .graha(.sun), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        let sastra = calculateDayNightSensitive(.graha(.jupiter), .graha(.saturn), .graha(.mercury), in: h, tropical: tropical, isDay: isDay)
        guard let punya, let sastra else { return nil }

        switch code {
        case .punya:
            return calculateDayNightSensitive(.graha(.moon), .graha(.sun), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .vidya:
            return calculateDayNightSensitive(.graha(.sun), .graha(.moon), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .sastra:
            return calculateDayNightSensitive(.graha(.jupiter), .graha(.saturn), .graha(.mercury), in: h, tropical: tropical, isDay: isDay)
        case .yasas:
            return calculateDayNightSensitive(.graha(.jupiter), .degree(punya), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .mitra:
            return calculateDayNightSensitive(.graha(.jupiter), .degree(punya), .graha(.venus), in: h, tropical: tropical, isDay: isDay)
        case .mahatmya:
            return calculateDayNightSensitive(.degree(punya), .graha(.mars), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .samartha:
            let lagnaLord = VedicSignBodyGenerator.lordOfZodiacHouse(lagnaSign, in: h)
            let b: SahamaOperand = lagnaLord == .mars ? .graha(.jupiter) : .graha(.mars)
            let a: SahamaOperand = lagnaLord == .mars ? .graha(.mars) : .graha(lagnaLord)
            return calculateDayNightSensitive(b, a, .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .bhratri:
            return calculate(.graha(.jupiter), .graha(.saturn), .graha(.lagna), in: h, tropical: tropical)
        case .gaurava:
            return calculateDayNightSensitive(.graha(.jupiter), .graha(.moon), .graha(.sun), in: h, tropical: tropical, isDay: isDay)
        case .pitri, .rajya:
            return calculateDayNightSensitive(.graha(.saturn), .graha(.sun), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .matri:
            return calculateDayNightSensitive(.graha(.moon), .graha(.venus), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .putra:
            return calculateDayNightSensitive(.graha(.jupiter), .graha(.moon), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .jeeva:
            return calculateDayNightSensitive(.graha(.saturn), .graha(.jupiter), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .karma:
            return calculateDayNightSensitive(.graha(.mars), .graha(.mercury), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .roga:
            return calculateDayNightSensitive(.graha(.lagna), .graha(.moon), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .kali:
            return calculateDayNightSensitive(.graha(.jupiter), .graha(.mars), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .bandhu:
            return calculateDayNightSensitive(.graha(.mercury), .graha(.moon), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .mrityu:
            return calculate(.degree(lagnaBase.add(8.0 * 30.0)), .graha(.moon), .graha(.lagna), in: h, tropical: tropical)
        case .paradesa:
            let lord = VedicSignBodyGenerator.lordOfZodiacHouse(add(lagnaSign, 9), in: h)
            return calculate(.degree(lagnaBase.add(9.0 * 30.0)), .graha(lord), .graha(.lagna), in: h, tropical: tropical)
        case .artha:
            let lord = VedicSignBodyGenerator.lordOfZodiacHouse(add(lagnaSign, 2), in: h)
            return calculate(.degree(lagnaBase.add(2.0 * 30.0)), .graha(lord), .graha(.lagna), in: h, tropical: tropical)
        case .paradara:
            return calculateDayNightSensitive(.graha(.venus), .graha(.sun), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .vanik:
            return calculateDayNightSensitive(.graha(.moon), .graha(.mercury), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .karyasiddhi:
            let baseLord = isDay
                ? VedicSignBodyGenerator.lordOfZodiacHouse(sunSign, in: h)
                : VedicSignBodyGenerator.lordOfZodiacHouse(moonSign, in: h)
            return calculate(.graha(.saturn), isDay ? .graha(.sun) : .graha(.moon), .graha(baseLord), in: h, tropical: tropical)
        case .vivaha:
            return calculateDayNightSensitive(.graha(.venus), .graha(.saturn), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .santapa:
            return calculate(.graha(.saturn), .graha(.moon), .degree(lagnaBase.add(6.0 * 30.0)), in: h, tropical: tropical)
        case .sraddha:
            return calculateDayNightSensitive(.graha(.venus), .graha(.mars), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .preeti:
            return calculateDayNightSensitive(.degree(sastra), .degree(punya), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .jadya:
            return calculateDayNightSensitive(.graha(.mars), .graha(.saturn), .graha(.mercury), in: h, tropical: tropical, isDay: isDay)
        case .vyapara:
            return calculate(.graha(.mars), .graha(.saturn), .graha(.lagna), in: h, tropical: tropical)
        case .satru:
            return calculateDayNightSensitive(.graha(.mars), .graha(.saturn), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .jalapatana:
            return calculateDayNightSensitive(.degree(Degree(105.0)), .graha(.saturn), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .bandhana:
            return calculateDayNightSensitive(.degree(punya), .graha(.saturn), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .apamrityu:
            return calculateDayNightSensitive(.degree(lagnaBase.add(8.0 * 30.0)), .graha(.mars), .graha(.lagna), in: h, tropical: tropical, isDay: isDay)
        case .labha:
            let lord = VedicSignBodyGenerator.lordOfZodiacHouse(add(lagnaSign, 11), in: h)
            return calculate(.degree(lagnaBase.add(11.0 * 30.0)), .graha(lord), .graha(.lagna), in: h, tropical: tropical)
        }
    }

    private enum SahamaOperand {
        case graha(GrahaId)
        case degree(Degree)
    }

    private static func calculate(
        _ b: SahamaOperand,
        _ a: SahamaOperand,
        _ c: SahamaOperand,
        in h: Horoscope,
        tropical: Bool
    ) -> Degree? {
        guard let lonB = degree(b, in: h, tropical: tropical),
              let lonA = degree(a, in: h, tropical: tropical),
              let lonC = degree(c, in: h, tropical: tropical)
        else { return nil }

        var result = lonB.sub(lonA).add(lonC)
        if lonB.sub(lonA).isLessThanOrEqual(lonC.sub(lonA)) {
            result = result.add(30.0)
        }
        return result
    }

    private static func calculateDayNightSensitive(
        _ b: SahamaOperand,
        _ a: SahamaOperand,
        _ c: SahamaOperand,
        in h: Horoscope,
        tropical: Bool,
        isDay: Bool
    ) -> Degree? {
        guard let lonB = degree(b, in: h, tropical: tropical),
              let lonA = degree(a, in: h, tropical: tropical),
              let lonC = degree(c, in: h, tropical: tropical)
        else { return nil }

        var result = isDay ? lonB.sub(lonA).add(lonC) : lonA.sub(lonB).add(lonC)
        if lonB.sub(lonA).isLessThanOrEqual(lonC.sub(lonA)) {
            result = result.add(30.0)
        }
        return result
    }

    private static func degree(_ operand: SahamaOperand, in h: Horoscope, tropical: Bool) -> Degree? {
        switch operand {
        case .graha(let graha):
            return degree(graha, in: h, tropical: tropical)
        case .degree(let degree):
            return degree
        }
    }

    private static func sign(of graha: GrahaId, in h: Horoscope, tropical: Bool) -> ZodiacSign.Name? {
        guard let degree = degree(graha, in: h, tropical: tropical) else { return nil }
        return degree.toZodiacSignCode()
    }

    private static func add(_ sign: ZodiacSign.Name, _ houses: Int) -> ZodiacSign.Name {
        ZodiacSign.Name(rawValue: Varga.add(sign.rawValue, houses)) ?? .Unknown
    }
}

public enum VedicSignBodyGenerator {
    public static func populateSignBased(into h: inout Horoscope) {
        for body in bhavaArudhas(in: h) + grahaArudhas(in: h) + varnadas(in: h) {
            h.add(body)
        }
    }

    public static func lordOfZodiacHouse(_ sign: ZodiacSign.Name, in h: Horoscope) -> GrahaId {
        switch sign {
        case .aquarius:
            return strongerCoLord(.rahu, .saturn, in: h).stronger
        case .scorpio:
            return strongerCoLord(.kethu, .mars, in: h).stronger
        default:
            return VedicLookup.SimpleLordOfZodiacHouse(sign)
        }
    }

    private static func bhavaArudhas(in h: Horoscope) -> [VedicSignBody] {
        guard let lagnaSign = sign(of: .lagna, in: h) else { return [] }
        let names: [VedicSignBody.Code] = [
            .bhavaArudhaAL, .bhavaArudhaA2, .bhavaArudhaA3, .bhavaArudhaA4, .bhavaArudhaA5,
            .bhavaArudhaA6, .bhavaArudhaA7, .bhavaArudhaA8, .bhavaArudhaA9, .bhavaArudhaA10,
            .bhavaArudhaA11, .bhavaArudhaUL,
        ]

        var result: [VedicSignBody] = []
        for house in 1...12 {
            let houseSign = add(lagnaSign, house)
            let lords = coLords(for: houseSign, in: h)
            if let first = bhavaArudha(houseSign: houseSign, lord: lords.stronger, code: names[house - 1], isSecondary: false, in: h) {
                result.append(first)
            }
            if let weaker = lords.weaker,
               let secondary = bhavaArudha(houseSign: houseSign, lord: weaker, code: names[house - 1], isSecondary: true, in: h),
               secondary.sign != result.last?.sign {
                result.append(secondary)
            }
        }
        return result
    }

    private static func bhavaArudha(
        houseSign: ZodiacSign.Name,
        lord: GrahaId,
        code: VedicSignBody.Code,
        isSecondary: Bool,
        in h: Horoscope
    ) -> VedicSignBody? {
        guard let lordSign = sign(of: lord, in: h) else { return nil }
        let rel = housesBetween(houseSign, lordSign)
        var arudha = add(lordSign, rel)
        let rel2 = housesBetween(houseSign, arudha)
        if rel2 == 1 || rel2 == 7 {
            arudha = add(arudha, 10)
        }
        return VedicSignBody(code, sign: arudha, isSecondary: isSecondary)
    }

    private static func grahaArudhas(in h: Horoscope) -> [VedicSignBody] {
        guard let lagnaSign = sign(of: .lagna, in: h) else { return [] }
        let parameters: [(ZodiacSign.Name, GrahaId, VedicSignBody.Code)] = [
            (.aries, .mars, .grahaArudhaMars),
            (.taurus, .venus, .grahaArudhaVenus),
            (.gemini, .mercury, .grahaArudhaMercury),
            (.cancer, .moon, .grahaArudhaMoon),
            (.leo, .sun, .grahaArudhaSun),
            (.virgo, .mercury, .grahaArudhaMercury),
            (.libra, .venus, .grahaArudhaVenus),
            (.scorpio, .mars, .grahaArudhaMars),
            (.sagittarius, .jupiter, .grahaArudhaJupiter),
            (.capricorn, .saturn, .grahaArudhaSaturn),
            (.aquarius, .saturn, .grahaArudhaSaturn),
            (.pisces, .jupiter, .grahaArudhaJupiter),
            (.scorpio, .kethu, .grahaArudhaKethu),
            (.aquarius, .rahu, .grahaArudhaRahu),
        ]

        return parameters.compactMap { sourceSign, graha, code in
            guard let grahaSign = sign(of: graha, in: h) else { return nil }
            let rel = housesBetween(grahaSign, sourceSign)
            let housesFromLagna = housesBetween(lagnaSign, sourceSign)
            var arudha = add(sourceSign, rel)
            let rel2 = housesBetween(grahaSign, arudha)
            if rel2 == 1 || rel2 == 7 {
                arudha = add(arudha, 10)
            }
            return VedicSignBody(
                code,
                sign: arudha,
                relatedGraha: graha,
                housesBetweenLagna: housesFromLagna
            )
        }
    }

    private static func varnadas(in h: Horoscope) -> [VedicSignBody] {
        guard let lagnaSign = sign(of: .lagna, in: h),
              let horaLagna = h.bodies.compactMap({ $0 as? VedicSpecialBody }).first(where: { $0.code == .specialLagna(.hora) })
        else { return [] }
        let horaLagnaSign = horaLagna.sidereal.sign?.code ?? horaLagna.sidereal.longitude.toZodiacSignCode()

        // JHora preserves the Lagna's intra-sign longitude in all Varnada Lagnas
        let lagnaLon = h.graha(.lagna)?.sidereal.longitude.value ?? 0
        let lagnaInSign = lagnaLon.truncatingRemainder(dividingBy: 30.0)

        let codes: [VedicSignBody.Code] = [
            .varnadaLagna, .varnada2, .varnada3, .varnada4, .varnada5, .varnada6,
            .varnada7, .varnada8, .varnada9, .varnada10, .varnada11, .varnada12,
        ]

        return (1...12).compactMap { index in
            let lagnaHouseSign = add(lagnaSign, index)
            let horaHouseSign = add(horaLagnaSign, index)
            let lagnaCount = odd(lagnaHouseSign)
                ? housesBetween(.aries, lagnaHouseSign)
                : housesBetweenReverse(.pisces, lagnaHouseSign)
            let horaCount = odd(horaHouseSign)
                ? housesBetween(.aries, horaHouseSign)
                : housesBetweenReverse(.pisces, horaHouseSign)
            let sum = odd(lagnaHouseSign) == odd(horaHouseSign)
                ? lagnaCount + horaCount
                : max(lagnaCount, horaCount) - min(lagnaCount, horaCount)
            let varnada = odd(lagnaHouseSign) ? add(.aries, sum) : addReverse(.pisces, sum)
            return VedicSignBody(codes[index - 1], sign: varnada, longitudeInSign: lagnaInSign)
        }
    }

    private static func coLords(for sign: ZodiacSign.Name, in h: Horoscope) -> (stronger: GrahaId, weaker: GrahaId?) {
        switch sign {
        case .aquarius:
            let ranked = strongerCoLord(.rahu, .saturn, in: h)
            return (ranked.stronger, ranked.weaker)
        case .scorpio:
            let ranked = strongerCoLord(.kethu, .mars, in: h)
            return (ranked.stronger, ranked.weaker)
        default:
            return (VedicLookup.SimpleLordOfZodiacHouse(sign), nil)
        }
    }

    private static func strongerCoLord(_ first: GrahaId, _ second: GrahaId, in h: Horoscope) -> (stronger: GrahaId, weaker: GrahaId) {
        let rules: [(GrahaId, GrahaId, Horoscope) -> Bool?] = [
            strongerByNotInOwnHouse,
            strongerByAspectsRasi,
            strongerByExaltation,
            strongerByRasiNature,
            strongerByNarayanaDasaLength,
            strongerByLongitude,
        ]

        for rule in rules {
            if let firstIsStronger = rule(first, second, h) {
                return firstIsStronger ? (first, second) : (second, first)
            }
        }
        return (first, second)
    }

    private static func strongerByNotInOwnHouse(_ first: GrahaId, _ second: GrahaId, _ h: Horoscope) -> Bool? {
        guard let firstBody = h.graha(first), let secondBody = h.graha(second) else { return nil }
        let firstValue = VedicPlanetAttributes.isInOwnHouse(firstBody) ? 0 : 1
        let secondValue = VedicPlanetAttributes.isInOwnHouse(secondBody) ? 0 : 1
        return compare(firstValue, secondValue)
    }

    private static func strongerByAspectsRasi(_ first: GrahaId, _ second: GrahaId, _ h: Horoscope) -> Bool? {
        guard let firstSign = sign(of: first, in: h), let secondSign = sign(of: second, in: h) else { return nil }
        return compare(aspectsRasiScore(firstSign, in: h), aspectsRasiScore(secondSign, in: h))
    }

    private static func strongerByExaltation(_ first: GrahaId, _ second: GrahaId, _ h: Horoscope) -> Bool? {
        guard let firstBody = h.graha(first), let secondBody = h.graha(second) else { return nil }
        return compare(
            VedicPlanetAttributes(firstBody).exaltationScore,
            VedicPlanetAttributes(secondBody).exaltationScore
        )
    }

    private static func strongerByRasiNature(_ first: GrahaId, _ second: GrahaId, _ h: Horoscope) -> Bool? {
        guard let firstSign = sign(of: first, in: h), let secondSign = sign(of: second, in: h) else { return nil }
        return compare(rasiNatureScore(firstSign), rasiNatureScore(secondSign))
    }

    private static func strongerByNarayanaDasaLength(_ first: GrahaId, _ second: GrahaId, _ h: Horoscope) -> Bool? {
        guard let firstSign = sign(of: first, in: h), let secondSign = sign(of: second, in: h) else { return nil }
        return compare(narayanaDasaLength(firstSign, in: h), narayanaDasaLength(secondSign, in: h))
    }

    private static func strongerByLongitude(_ first: GrahaId, _ second: GrahaId, _ h: Horoscope) -> Bool? {
        guard let firstBody = h.graha(first), let secondBody = h.graha(second) else { return nil }
        return compare(
            VedicPlanetAttributes.karakaLongitude(firstBody),
            VedicPlanetAttributes.karakaLongitude(secondBody)
        )
    }

    private static func aspectsRasiScore(_ target: ZodiacSign.Name, in h: Horoscope) -> Int {
        var score = 0
        if let jupiter = sign(of: .jupiter, in: h), rasiDristi(from: jupiter, to: target) || jupiter == target {
            score += 1
        }
        if let mercury = sign(of: .mercury, in: h), rasiDristi(from: mercury, to: target) || mercury == target {
            score += 1
        }
        let lord = VedicLookup.SimpleLordOfZodiacHouse(target)
        if let lordSign = sign(of: lord, in: h), rasiDristi(from: lordSign, to: target) || lordSign == target {
            score += 1
        }
        return score
    }

    private static func rasiDristi(from source: ZodiacSign.Name, to target: ZodiacSign.Name) -> Bool {
        let sourceMod = source.rawValue % 3
        let targetMod = target.rawValue % 3
        switch sourceMod {
        case 1:
            return targetMod == 2 && add(source, 2) != target
        case 2:
            return targetMod == 1 && addReverse(source, 2) != target
        default:
            return targetMod == 0
        }
    }

    private static func rasiNatureScore(_ sign: ZodiacSign.Name) -> Int {
        switch sign.rawValue % 3 {
        case 1: return 1
        case 2: return 2
        default: return 3
        }
    }

    private static func narayanaDasaLength(_ sign: ZodiacSign.Name, in h: Horoscope) -> Int {
        let lord = VedicLookup.SimpleLordOfZodiacHouse(sign)
        guard let lordBody = h.graha(lord) else { return 0 }
        let lordSign = lordBody.sidereal.sign?.code ?? lordBody.sidereal.longitude.toZodiacSignCode()

        var length = isOddFooted(sign) ? housesBetween(sign, lordSign) : housesBetweenReverse(sign, lordSign)
        if VedicPlanetAttributes.isExalted(lordBody) {
            length += 1
        } else if VedicPlanetAttributes.isDebilitated(lordBody) {
            length -= 1
        }
        return FixNumber.withinRange(length - 1, lower: 1, upper: 12)
    }

    private static func isOddFooted(_ sign: ZodiacSign.Name) -> Bool {
        switch sign {
        case .aries, .taurus, .gemini, .libra, .scorpio, .sagittarius:
            return true
        default:
            return false
        }
    }

    private static func compare<T: Comparable>(_ first: T, _ second: T) -> Bool? {
        if first > second { return true }
        if second > first { return false }
        return nil
    }

    private static func sign(of graha: GrahaId, in h: Horoscope) -> ZodiacSign.Name? {
        guard let body = h.graha(graha) else { return nil }
        return body.sidereal.sign?.code ?? body.sidereal.longitude.toZodiacSignCode()
    }

    private static func add(_ sign: ZodiacSign.Name, _ houses: Int) -> ZodiacSign.Name {
        ZodiacSign.Name(rawValue: Varga.add(sign.rawValue, houses)) ?? .Unknown
    }

    private static func addReverse(_ sign: ZodiacSign.Name, _ houses: Int) -> ZodiacSign.Name {
        ZodiacSign.Name(rawValue: Varga.addReverse(sign.rawValue, houses)) ?? .Unknown
    }

    private static func housesBetween(_ start: ZodiacSign.Name, _ end: ZodiacSign.Name) -> Int {
        Varga.numHousesBetween(start.rawValue, end.rawValue)
    }

    private static func housesBetweenReverse(_ start: ZodiacSign.Name, _ end: ZodiacSign.Name) -> Int {
        FixNumber.withinRange(14 - housesBetween(start, end), lower: 1, upper: 12)
    }

    private static func odd(_ sign: ZodiacSign.Name) -> Bool {
        Varga.isOdd(sign.rawValue)
    }
}
