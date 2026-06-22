
public struct SBCDisplayNameProvider: Sendable {
    private let display: DisplayContext

    public init(_ display: DisplayContext) {
        self.display = display
    }

    public func consonents() -> SBCConsonents {
        Self.consonents(for: display)
    }

    public static func consonents(for display: DisplayContext) -> SBCConsonents {
        switch display.Bodies.DisplayLanguage {
        case .English, .Tamil:
            return englishConsonents(display)
        }
    }

    private static func englishConsonents(_ display: DisplayContext) -> SBCConsonents {
        var english = display
        english.Bodies.DisplayLanguage = .English

        func star(_ name: Nakshatra28.Name) -> String {
            Nakshatra28Names.Abbr_English(code: name)
        }

        func sign(_ name: ZodiacSign.Name) -> String {
            ZodiacSign(name, with: english).abbr
        }

        return SBCConsonents(cells: [
            ["A"], [star(.Krittika)], [star(.Rohini)], [star(.Mrigarirsa)], [star(.Aridra)], [star(.Punarvasu)], [star(.Pushya)], [star(.Aslesha)], ["AA"],
            [star(.Bharani)], ["O"], ["A"], ["VA"], ["KA"], ["HA"], ["DA"], ["OO"], [star(.Makha)],
            [star(.Aswini)], ["LA"], ["LRI"], [sign(.taurus)], [sign(.gemini)], [sign(.cancer)], ["LREE"], ["MA"], [star(.PoorvaPhalguni)],
            [star(.Revati)], ["CHA"], [sign(.aries)], ["O"], ["SUN", "TUE"], ["OU"], [sign(.leo)], ["TA"], [star(.UttaraPhalguni)],
            [star(.UttaraBhadra)], ["DHA"], [sign(.pisces)], ["FRI"], ["SAT"], ["MON", "WED"], [sign(.virgo)], ["PA"], [star(.Hasta)],
            [star(.PoorvaBhadra)], ["SA"], [sign(.aquarius)], ["AHA"], ["THU"], ["AM"], [sign(.libra)], ["RA"], [star(.Chittra)],
            [star(.Satabisha)], ["GA"], ["AEI"], [sign(.capricorn)], [sign(.sagittarius)], [sign(.scorpio)], ["AE"], ["THA"], [star(.Swati)],
            [star(.Dhanishta)], ["REE"], ["KHA"], ["JA"], ["BHA"], ["YA"], ["NA"], ["RE"], [star(.Vishaka)],
            ["EE"], [star(.Sravana)], [star(.Abhijit)], [star(.UttaraShada)], [star(.PoorvaShada)], [star(.Moola)], [star(.Jyestha)], [star(.Anuradha)], ["E"],
        ])
    }
}
