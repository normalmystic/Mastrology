import Foundation

public extension PPTransitSamples {
    static var allPDFExamples: [PPTransitSample] {
        [
            example1, example2, example3, example4, example5, example6, example7,
            example8, example9, example10, example11, example12, example13, example14,
            example15, example16, example17, example18, example19, example20, example21,
            example22, example23, example24, example25, example26, example27, example28,
            example29, example30, example31, example32, example33, example34, example35,
            example36, example37, example38, example39, example40, example41,
        ]
    }

    // MARK: - Places

    static let pondicherry = Place(
        "Pondicherry",
        longitude: 78.25,
        latitude: 9.833333,
        timezoneAbbr: "IST"
    )
    static let amaravati = Place(
        "Amaravati",
        longitude: 80.366667,
        latitude: 16.583333,
        timezoneAbbr: "IST"
    )
    static let honolulu = Place(
        "Honolulu",
        longitude: -157.866667,
        latitude: 21.3,
        timezoneOffsetHours: -10
    )
    static let guntur = Place(
        "Guntur",
        longitude: 80.466667,
        latitude: 16.3,
        timezoneAbbr: "IST"
    )
    static let vijayawada = Place(
        "Vijayawada",
        longitude: 80.616667,
        latitude: 16.516667,
        timezoneAbbr: "IST"
    )
    static let idar = Place(
        "Idar",
        longitude: 73.0,
        latitude: 23.833333,
        timezoneAbbr: "IST"
    )
    static let calcuttaLMT = Place(
        "Calcutta",
        longitude: 88.5,
        latitude: 22.666667,
        timezoneOffsetHours: 5.9
    )
    static let mumbai = Place(
        "Mumbai",
        longitude: 72.833333,
        latitude: 18.966667,
        timezoneAbbr: "IST"
    )
    static let brookline = Place(
        "Brookline",
        longitude: -71.116667,
        latitude: 42.333333,
        timezoneOffsetHours: -4
    )
    static let allahabad = Place(
        "Allahabad",
        longitude: 81.85,
        latitude: 25.45,
        timezoneAbbr: "IST"
    )
    static let manhattan = Place(
        "Manhattan",
        longitude: -73.966667,
        latitude: 40.783333,
        timezoneOffsetHours: -4
    )
    static let lucknow = Place(
        "Lucknow",
        longitude: 80.916667,
        latitude: 26.85,
        timezoneAbbr: "IST"
    )
    static let newHaven = Place(
        "New Haven",
        longitude: -72.933333,
        latitude: 41.3,
        timezoneOffsetHours: -4
    )
    static let dharmasthala = Place(
        "Dharmasthala",
        longitude: 75.383333,
        latitude: 12.95,
        timezoneAbbr: "IST"
    )
    static let machilipatnam = Place(
        "Machilipatnam",
        longitude: 81.133333,
        latitude: 16.166667,
        timezoneAbbr: "IST"
    )
    static let eluru = Place(
        "Eluru",
        longitude: 81.1,
        latitude: 16.7,
        timezoneAbbr: "IST"
    )

    // MARK: - Principle 1, stationary examples

    static let example1 = sample(
        "Ex1", "Experience of Self",
        birth: birth("Ramana Maharshi", 1879, 12, 30, 1, 2, 0, pondicherry),
        event: event(1896, 7, 17, .spiritual, .stationary, .vimsamsa,
            anchors: [anchor(1896, 7, 15, .stationary, [.saturn], ["21Li09"], .vimsamsa, ["3Ge01"],
                [contact(.saturn, "Saturn", "3Le57", .quarter, "12th lord aspecting 12th-from-AK Moon")])],
            conclusion: "Stationary Saturn in D-20 aspects natal Saturn, the liberation-sensitive 12th lord.")
    )

    static let example2 = sample(
        "Ex2", "Spiritual Experience",
        birth: birth("Ex2 native", 1970, 4, 4, 17, 50, 40, machilipatnam),
        event: event(2005, 6, 10, .spiritual, .stationary, .vimsamsa,
            anchors: [anchor(2005, 6, 5, .stationary, [.jupiter], ["16Vi08"], .vimsamsa, ["22Ge42"],
                [contact(.jupiter, "Mercury", "25Ge20", .conjunction, "lagna lord and 12th lord from AK Moon")])],
            conclusion: "Stationary Jupiter in D-20 conjoins natal Mercury, a liberation significator.")
    )

    static let example3 = sample(
        "Ex3", "Childbirth",
        birth: birth("Ex3 native", 1975, 7, 13, 16, 4, 10, eluru),
        event: event(2004, 5, 5, .progeny, .stationary, .saptamsa,
            anchors: [anchor(2004, 5, 4, .stationary, [.jupiter], ["16Le08"], .saptamsa, ["22Sc57"],
                [contact(.jupiter, "Mars", "23Cn46", .half, "5th lord of children")])],
            conclusion: "Stationary Jupiter in D-7 aspects natal Mars, the 5th lord.")
    )

    static let example4 = sample(
        "Ex4", "Childbirth",
        birth: birth("Ex4 native", 1970, 4, 4, 17, 50, 0, machilipatnam),
        event: event(1998, 8, 21, .progeny, .stationary, .saptamsa,
            anchors: [anchor(1998, 8, 15, .stationary, [.saturn], ["10Ar56"], .saptamsa, ["16Ge30"],
                [contact(.saturn, "Jupiter", "16Sg18", .full, "lagna lord and child karaka")])],
            conclusion: "Stationary Saturn in D-7 aspects natal Jupiter.")
    )

    static let example5 = sample(
        "Ex5", "Childbirth",
        birth: birth("Ex5 native", 1971, 3, 31, 4, 56, 0, amaravati),
        event: event(2000, 1, 12, .progeny, .stationary, .saptamsa,
            anchors: [anchor(1999, 12, 20, .stationary, [.jupiter], ["2Ar18"], .saptamsa, ["16Ar03"],
                [contact(.jupiter, "Moon", "18Le32", .half, "lagna lord")])],
            conclusion: "Stationary Jupiter in D-7 aspects natal Moon, the lagna lord.")
    )

    static let example6 = sample(
        "Ex6", "Marriage",
        birth: birth("Ex6 native", 1962, 8, 4, 19, 24, 20, honolulu),
        event: event(1992, 10, 3, .marriage, .stationary, .navamsa,
            anchors: [anchor(1992, 10, 15, .stationary, [.saturn], ["19Cp12"], .navamsa, ["22Ge45"],
                [contact(.saturn, "Lagna", "23Le41", .quarter, "Saturn is 7th lord")])],
            conclusion: "Stationary Saturn in D-9 aspects the natal navamsa lagna.")
    )

    static let example7 = sample(
        "Ex7", "Marriage",
        birth: birth("Ex7 native", 1970, 4, 4, 17, 50, 0, machilipatnam),
        event: event(
            1993, 8, 1, .marriage, .stationary, .navamsa,
            anchors: [
                anchor(
                    1993, 6, 10,
                    .stationary,
                    [.saturn],
                    ["7Aq42"],
                    .navamsa,
                    ["9Sg14"],
                    [
                        contact(.saturn, "Mars", "10Sg19", .conjunction, "7th lord"),
                    ]
                ),
            ],
            conclusion: "Stationary Saturn in D-9 contacts natal Mars, the 7th lord."
        )
    )

    static let example8 = sample(
        "Ex8", "Marriage",
        birth: birth("Ex8 native", 1971, 9, 12, 8, 25, 0, guntur),
        event: event(1993, 8, 1, .marriage, .stationary, .navamsa,
            anchors: [anchor(1993, 6, 10, .stationary, [.saturn], ["7Aq42"], .navamsa, ["9Sg14"],
                [contact(.saturn, "A7", "10Vi21", .quarter, "arudha pada of the 7th house")])],
            conclusion: "Stationary Saturn in D-9 aspects A7.")
    )

    static let example9 = sample(
        "Ex9", "Going Abroad",
        birth: birth("Ex9 native", 1976, 4, 25, 2, 32, 0, vijayawada),
        event: event(1997, 8, 5, .abroad, .stationary, .chaturthamsa,
            anchors: [anchor(1997, 8, 1, .stationary, [.saturn], ["27Pi40"], .chaturthamsa, ["20Sg41"],
                [contact(.saturn, "Venus", "21Sg46", .conjunction, "lagna lord")])],
            conclusion: "Stationary Saturn in D-4 conjoins natal Venus, the lagna lord.")
    )

    static let example10 = sample(
        "Ex10", "Going Abroad",
        birth: birth("Ex10 native", 1972, 5, 14, 8, 13, 30, idar),
        event: event(2002, 2, 17, .abroad, .stationary, .chaturthamsa,
            anchors: [anchor(2002, 2, 7, .stationary, [.saturn], ["15Ta17"], .chaturthamsa, ["1Sc08"],
                [contact(.saturn, "Saturn", "1Sc36", .conjunction, "9th lord aspecting 12th")])],
            conclusion: "Stationary Saturn in D-4 conjoins natal Saturn.")
    )

    static let example11 = sample(
        "Ex11", "Major Vehicular Accident",
        birth: birth("Ex11 native", 1970, 4, 4, 17, 50, 0, machilipatnam),
        event: event(1996, 12, 5, .accident, .stationary, .shodasamsa,
            anchors: [anchor(1996, 12, 3, .stationary, [.saturn], ["7Pi56"], .shodasamsa, ["23Sc07"],
                [contact(.saturn, "Moon", "25Sc31", .conjunction, "lagna lord; Saturn is maraka")])],
            conclusion: "Stationary Saturn in D-16 conjoins natal Moon.")
    )

    static let example12 = sample(
        "Ex12", "Minor Vehicular Accident",
        birth: birth("Ex12 native", 1970, 4, 4, 17, 50, 0, machilipatnam),
        event: event(2013, 2, 11, .accident, .stationary, .shodasamsa,
            anchors: [anchor(2013, 1, 30, .stationary, [.jupiter], ["13Ta25"], .shodasamsa, ["25Ar19"],
                [contact(.jupiter, "Venus", "24Le52", .half, "4th lord")])],
            conclusion: "Stationary Jupiter in D-16 aspects natal Venus, the 4th lord.")
    )

    static let example13 = sample(
        "Ex13", "Job Promotion",
        birth: birth("Ex13 native", 1970, 4, 4, 17, 50, 0, machilipatnam),
        event: event(2008, 9, 30, .career, .stationary, .dasamsaJHora,
            anchors: [anchor(2008, 9, 7, .stationary, [.jupiter], ["19Sg41"], .dasamsaJHora, ["16Ge52"],
                [contact(.jupiter, "Sun", "19Sg52", .full, "lagna lord in 5th", orb: 3.1)])],
            conclusion: "Stationary Jupiter in D-10 aspects natal Sun."),
        sourceIssue: "Computed contact is at the stated 3 degree boundary."
    )

    static let example14 = sample(
        "Ex14", "Sudden Limelight",
        birth: birth("Swami Vivekananda", 1863, 1, 12, 18, 32, 50, calcuttaLMT),
        event: event(1893, 9, 11, .fame, .stationary, .dasamsaJHora,
            // The fixture stores the PDF/source contact geometry and relaxed orb.
            // Current analyzer output with the supplied D-10 transit override
            // confirms Jupiter -> natal Mars at the computed natal D-10 Mars
            // longitude; see `PPTransitCustomScenarioTests`.
            anchors: [anchor(1893, 9, 19, .stationary, [.jupiter], ["10Ta13"], .dasamsaJHora, ["17Ge46"],
                [contact(.jupiter, "Mars", "14Ge38", .conjunction, "yogakaraka", orb: 3.2)])],
            conclusion: "Stationary Jupiter in D-10 conjoins natal Mars."),
        sourceIssue: "Computed contact is slightly looser than 3 degrees."
    )

    // MARK: - Principle 2, multi-event career/finance example

    static let example15 = sample(
        "Ex15", "Sachin Tendulkar Career Sequence",
        birth: birth("Sachin Tendulkar", 1973, 4, 24, 13, 0, 0, mumbai),
        events: [
            event(
                "Event 1", 1989, 12, 16, .career, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        1989, 12, 16,
                        .conjunction,
                        [.saturn, .mercury],
                        ["21Sg17", "21Sg17"],
                        .dasamsaJHora,
                        ["2Cn53", "2Cn53"],
                        [
                            contact(.saturn, "Mercury", "1Aq18", .threeQuarter, "5th lord in 10th"),
                            contact(.saturn, "Venus", "4Vi03", .quarter, "1st lord in 5th"),
                        ]
                    ),
                ],
                conclusion: "Saturn-Mercury conjunction activates fame points."
            ),
            event(
                "Event 2", 1990, 8, 14, .career, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        1990, 8, 15,
                        .trine240,
                        [.saturn, .mercury],
                        ["27Sg14", "27Le14"],
                        .dasamsaJHora,
                        ["2Vi19", "2Ta19"],
                        [
                            contact(.saturn, "Venus", "4Vi03", .conjunction, "1st lord in 5th"),
                        ]
                    ),
                ],
                conclusion: "Saturn-Mercury trine activates Venus."
            ),
            event(
                "Event 3", 1992, 2, 3, .career, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        1992, 2, 24,
                        .conjunction,
                        [.saturn, .mercury],
                        ["17Cp21", "17Cp21"],
                        .dasamsaJHora,
                        ["6Sg33", "6Sg33"],
                        [
                            contact(.saturn, "Venus", "4Vi03", .quarter, "1st lord in 5th"),
                        ]
                    ),
                ],
                conclusion: "Saturn-Mercury conjunction aspects Venus."
            ),
            event(
                "Event 4", 1994, 3, 27, .career, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        1994, 3, 24,
                        .conjunction,
                        [.saturn, .mercury],
                        ["13Aq51", "13Aq51"],
                        .dasamsaJHora,
                        ["18Ge29", "18Ge29"],
                        [
                            contact(.saturn, "Saturn", "16Cp00", .threeQuarter, "9th and 10th lord"),
                        ]
                    ),
                ],
                conclusion: "Saturn-Mercury conjunction aspects natal Saturn."
            ),
            event(
                "Event 5", 1996, 3, 17, .career, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        1996, 3, 23,
                        .conjunction,
                        [.saturn, .mercury],
                        ["5Pi30", "5Pi30"],
                        .dasamsaJHora,
                        ["5Ge58", "5Ge58"],
                        [
                            contact(.saturn, "Venus", "4Vi03", .threeQuarter, "1st lord in 5th"),
                        ]
                    ),
                ],
                conclusion: "Saturn-Mercury conjunction aspects Venus."
            ),
            event(
                "Event 6", 1996, 8, 1, .career, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        1996, 7, 20,
                        .trine120,
                        [.saturn, .mercury],
                        ["14Pi43", "14Cn43"],
                        .dasamsaJHora,
                        ["2Pi45", "2Cn45"],
                        [
                            contact(.saturn, "Venus", "4Vi03", .full, "1st lord in 5th"),
                            contact(.mercury, "Mercury", "1Aq18", .threeQuarter, "5th lord in 10th"),
                        ]
                    ),
                ],
                conclusion: "Saturn-Mercury trine activates achievement points."
            ),
            event(
                "Event 7", 2008, 1, 4, .career, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        2007, 12, 23,
                        .conjunction,
                        [.jupiter, .sun],
                        ["8Sg11", "8Sg11"],
                        .dasamsaJHora,
                        ["21Aq50", "21Aq50"],
                        [
                            contact(.jupiter, "Mars", "21Le12", .full, "12th lord in 4th"),
                        ]
                    ),
                ],
                conclusion: "Jupiter-Sun conjunction gives relief in career."
            ),
            event(
                "Event 8", 1995, 10, 15, .finance, .mutualAspect, .horaParivrittiDwaya,
                anchors: [
                    anchor(
                        1995, 11, 15,
                        .conjunction,
                        [.jupiter, .mars],
                        ["26Sc31", "26Sc31"],
                        .horaParivrittiDwaya,
                        ["6Ge58", "6Ge58"],
                        [
                            contact(.jupiter, "Saturn", "9Ge12", .conjunction, "yogakaraka linking gains"),
                        ]
                    ),
                ],
                conclusion: "Jupiter-Mars conjunction in D-2 activates financial-gain Saturn."
            ),
        ]
    )

    // MARK: - Principle 2, single-event examples

    static let example16 = sample(
        "Ex16", "Marriage",
        birth: example6.birth,
        event: event(
            1992, 10, 3, .marriage, .mutualAspect, .navamsa,
            anchors: [
                anchor(
                    1992, 9, 7,
                    .opposition180,
                    [.rahu, .mars],
                    ["4Sg57", "4Ge57"],
                    .navamsa,
                    ["14Ta30", "14Sc30"],
                    [
                        contact(.rahu, "Rahu", "16Ta06", .conjunction, "7th lord"),
                        contact(.mars, "Rahu", "16Ta06", .full, "7th lord"),
                    ]
                ),
            ],
            conclusion: "Rahu-Mars samasaptaka activates natal Rahu."
        )
    )

    static let example17 = sample(
        "Ex17", "Marriage - mutual aspect",
        birth: example7.birth,
        event: event(
            1993, 8, 1, .marriage, .mutualAspect, .navamsa,
            anchors: [
                anchor(
                    1993, 6, 23,
                    .opposition180,
                    [.saturn, .mars],
                    ["7Aq33", "7Le33"],
                    .navamsa,
                    ["7Sg54", "7Ge54"],
                    [
                        contact(.saturn, "Mars", "10Sg19", .conjunction, "7th lord"),
                        contact(.mars, "Mars", "10Sg19", .full, "7th lord"),
                    ]
                ),
            ],
            conclusion: "Saturn-Mars samasaptaka activates the D-9 7th lord."
        )
    )

    static let example18 = sample(
        "Ex18", "Marriage",
        birth: birth("Ex18 native", 1973, 7, 26, 21, 48, 10, guntur),
        event: event(
            1999, 1, 24, .marriage, .mutualAspect, .navamsa,
            anchors: [
                anchor(
                    1999, 2, 11,
                    .opposition180,
                    [.sun, .rahu],
                    ["29Cp27", "29Cn27"],
                    .navamsa,
                    ["24Vi59", "24Pi59"],
                    [
                        contact(.rahu, "Mars", "24Pi11", .conjunction, "9th lord"),
                        contact(.sun, "Mars", "24Pi11", .full, "9th lord"),
                    ]
                ),
            ],
            conclusion: "Sun-Rahu samasaptaka activates natal Mars."
        ),
        sourceIssue: "PDF Rahu rasi text corrected from Capricorn to Cancer."
    )

    static let example19 = sample(
        "Ex19", "Marriage",
        birth: example8.birth,
        event: event(
            1993, 8, 1, .marriage, .mutualAspect, .navamsa,
            anchors: [
                anchor(
                    1993, 5, 22,
                    .trine120,
                    [.rahu, .mars],
                    ["19Sc31", "19Cn31"],
                    .navamsa,
                    ["25Sg36", "25Sg36"],
                    [
                        contact(.rahu, "Mars", "26Ge26", .full, "7th lord"),
                        contact(.mars, "Mars", "26Ge26", .full, "7th lord"),
                    ]
                ),
            ],
            conclusion: "Rahu-Mars trine aspects natal Mars."
        )
    )

    static let example20 = sample(
        "Ex20", "Childbirth",
        birth: example3.birth,
        event: event(
            2004, 5, 5, .progeny, .mutualAspect, .saptamsa,
            anchors: [
                anchor(
                    2004, 4, 28,
                    .trine120,
                    [.sun, .jupiter],
                    ["16Ar12", "16Le12"],
                    .saptamsa,
                    ["23Cn21", "23Sc21"],
                    [
                        contact(.sun, "Mars", "23Cn50", .conjunction, "5th lord"),
                        contact(.jupiter, "Mars", "23Cn50", .half, "5th lord"),
                    ]
                ),
            ],
            conclusion: "Sun-Jupiter trine activates natal Mars."
        )
    )

    static let example21 = sample(
        "Ex21", "Childbirth",
        birth: example4.birth,
        event: event(
            1998, 8, 21, .progeny, .mutualAspect, .saptamsa,
            anchors: [
                anchor(
                    1998, 7, 20,
                    .trine120,
                    [.sun, .jupiter],
                    ["5Cn21", "5Pi21"],
                    .saptamsa,
                    ["22Sg35", "22Le35"],
                    [
                        contact(.jupiter, "Sun", "25Ar55", .half, "9th lord", orb: 3.4),
                        contact(.sun, "Sun", "25Ar55", .half, "9th lord", orb: 3.4),
                    ]
                ),
            ],
            conclusion: "Sun-Jupiter trine activates natal Sun."
        ),
        sourceIssue: "Computed contact is a known loose-orb case."
    )

    static let example22 = sample(
        "Ex22", "Childbirth",
        birth: example5.birth,
        event: event(
            2000, 1, 12, .progeny, .mutualAspect, .saptamsa,
            anchors: [
                anchor(
                    1999, 12, 1,
                    .opposition180,
                    [.jupiter, .venus],
                    ["2Ar53", "2Li53"],
                    .saptamsa,
                    ["20Ar11", "20Li11"],
                    [
                        contact(.jupiter, "Moon", "18Le32", .half, "lagna lord"),
                    ]
                ),
            ],
            conclusion: "Jupiter-Venus samasaptaka aspects natal Moon."
        )
    )

    static let example23 = sample(
        "Ex23", "Childbirth",
        birth: example18.birth,
        event: event(
            2003, 6, 21, .progeny, .mutualAspect, .saptamsa,
            anchors: [
                anchor(
                    2003, 6, 23,
                    .trine120,
                    [.mars, .saturn],
                    ["9Aq42", "9Ge42"],
                    .saptamsa,
                    ["7Ar57", "7Le57"],
                    [
                        contact(.mars, "Venus", "6Li59", .full, "moolatrikona and raja-yoga context"),
                        contact(.saturn, "Venus", "6Li59", .quarter, "moolatrikona and raja-yoga context"),
                    ]
                ),
            ],
            conclusion: "Mars-Saturn trine aspects natal Venus."
        )
    )

    static let example24 = sample(
        "Ex24", "Childbirth",
        birth: example8.birth,
        event: event(
            1996, 2, 18, .progeny, .mutualAspect, .saptamsa,
            anchors: [
                anchor(
                    1996, 2, 2,
                    .conjunction,
                    [.venus, .saturn],
                    ["29Aq36", "29Aq36"],
                    .saptamsa,
                    ["27Le12", "27Le12"],
                    [
                        contact(.venus, "Rahu", "27Aq52", .full, "5th lord in 5th"),
                        contact(.saturn, "Rahu", "27Aq52", .full, "5th lord in 5th"),
                    ]
                ),
            ],
            conclusion: "Venus-Saturn conjunction aspects natal Rahu."
        )
    )

    static let example25 = sample(
        "Ex25", "Going Abroad",
        birth: example9.birth,
        event: event(
            1997, 8, 5, .abroad, .mutualAspect, .chaturthamsa,
            anchors: [
                anchor(
                    1997, 7, 28,
                    .opposition180,
                    [.saturn, .mars],
                    ["27Pi40", "27Vi40"],
                    .chaturthamsa,
                    ["20Sg39", "20Ge39"],
                    [
                        contact(.saturn, "Venus", "21Sg46", .conjunction, "lagna lord"),
                        contact(.mars, "Venus", "21Sg46", .full, "lagna lord"),
                    ]
                ),
            ],
            conclusion: "Saturn-Mars samasaptaka activates natal Venus."
        )
    )

    static let example26 = sample(
        "Ex26", "Going Abroad",
        birth: example10.birth,
        event: event(
            2002, 2, 17, .abroad, .mutualAspect, .chaturthamsa,
            anchors: [
                anchor(
                    2002, 2, 16,
                    .trine240,
                    [.jupiter, .venus],
                    ["13Ge09", "13Aq09"],
                    .chaturthamsa,
                    ["22Vi36", "22Ta36"],
                    [
                        contact(.jupiter, "Rahu", "23Cp10", .half, "9th lord and abroad karaka"),
                        contact(.venus, "Rahu", "23Cp10", .half, "9th lord and abroad karaka"),
                    ]
                ),
            ],
            conclusion: "Jupiter-Venus trine activates natal Rahu."
        )
    )

    static let example27 = sample(
        "Ex27", "Going Abroad",
        birth: birth("Ex27 native", 1970, 4, 4, 17, 47, 8, machilipatnam),
        event: event(
            1991, 8, 15, .abroad, .mutualAspect, .chaturthamsa,
            anchors: [
                anchor(
                    1991, 6, 14,
                    .conjunction,
                    [.mars, .jupiter],
                    ["18Cn41", "18Cn41"],
                    .chaturthamsa,
                    ["14Cp45", "14Cp45"],
                    [
                        contact(.mars, "Jupiter", "13Cp36", .conjunction, "debilitated lagna lord joined exalted 9th lord"),
                        contact(.jupiter, "Jupiter", "13Cp36", .conjunction, "debilitated lagna lord joined exalted 9th lord"),
                    ]
                ),
            ],
            conclusion: "Mars-Jupiter conjunction activates natal Jupiter."
        )
    )

    static let example28 = sample(
        "Ex28", "Job Promotion",
        birth: example7.birth,
        event: event(
            2008, 8, 31, .career, .mutualAspect, .dasamsaJHora,
            anchors: [
                anchor(
                    1998, 8, 15,
                    .trine120,
                    [.mars, .jupiter],
                    ["4Cn03", "4Pi03"],
                    .dasamsaJHora,
                    ["19Li33", "19Ge33"],
                    [
                        contact(.jupiter, "Sun", "19Sg52", .full, "lagna lord in 5th"),
                        contact(.mars, "Jupiter", "19Cp00", .threeQuarter, "5th lord"),
                    ]
                ),
            ],
            conclusion: "Mars-Jupiter trine activates Sun and Jupiter career points."
        ),
        sourceIssue: "PDF event/anchor year mismatch retained as fixture issue."
    )

    static let example29 = sample(
        "Ex29", "First Job",
        birth: example27.birth,
        event: event(
            1993, 12, 9, .career, .mutualAspect, .dasamsaJHora,
            anchors: [
                anchor(
                    1993, 10, 12,
                    .trine120,
                    [.jupiter, .saturn],
                    ["1Li12", "1Aq12"],
                    .dasamsaJHora,
                    ["11Li56", "11Aq56"],
                    [
                        contact(.jupiter, "Mars", "8Cp08", .threeQuarter, "yogakaraka", orb: 3.9),
                        contact(.saturn, "Rahu", "12Le44", .full, "lagna occupant"),
                    ]
                ),
            ],
            conclusion: "Jupiter-Saturn trine activates Mars and Rahu."
        ),
        sourceIssue: "Mars contact is a known loose-orb case."
    )

    static let example30 = sample(
        "Ex30", "Political Power",
        birth: birth("John F Kennedy", 1917, 5, 29, 16, 0, 0, brookline),
        event: event(
            1960, 11, 7, .power, .mutualAspect, .dasamsaJHora,
            anchors: [
                anchor(
                    1960, 9, 10,
                    .conjunction,
                    [.jupiter, .venus],
                    ["12Sg23", "12Sg23"],
                    .dasamsaJHora,
                    ["3Ar49", "3Ar49"],
                    [
                        contact(.jupiter, "Saturn", "4Li03", .full, "exalted 10th lord"),
                        contact(.venus, "Saturn", "4Li03", .full, "exalted 10th lord"),
                    ]
                ),
            ],
            conclusion: "Jupiter-Venus conjunction aspects natal Saturn."
        )
    )

    static let example31 = sample(
        "Ex31", "Regaining Political Power",
        birth: birth("Indira Gandhi", 1917, 11, 19, 23, 5, 0, allahabad),
        event: event(
            1980, 1, 15, .power, .mutualAspect, .dasamsaJHora,
            anchors: [
                anchor(
                    1980, 1, 15,
                    .opposition180,
                    [.rahu, .venus],
                    ["7Le17", "7Aq17"],
                    .dasamsaJHora,
                    ["12Li46", "12Ar46"],
                    [
                        contact(.venus, "Saturn", "10Ar46", .conjunction, "lagna lord with neecha-bhanga"),
                        contact(.rahu, "Saturn", "10Ar46", .full, "lagna lord with neecha-bhanga"),
                    ]
                ),
            ],
            conclusion: "Rahu-Venus samasaptaka activates natal Saturn."
        )
    )

    static let example32 = sample(
        "Ex32", "Sudden Limelight",
        birth: example14.birth,
        event: event(
            1893, 9, 11, .fame, .mutualAspect, .dasamsaJHora,
            anchors: [
                anchor(
                    1893, 10, 8,
                    .conjunction,
                    [.sun, .saturn],
                    ["24Vi34", "24Vi34"],
                    .dasamsaJHora,
                    ["24Ta16", "24Ta16"],
                    [
                        contact(.sun, "Sun", "24Ta21", .conjunction, "lagna lord"),
                        contact(.saturn, "Jupiter", "21Sc32", .full, "5th lord"),
                    ]
                ),
            ],
            conclusion: "Sun-Saturn conjunction activates Sun and Jupiter."
        )
    )

    static let example33 = sample(
        "Ex33", "Horse-riding Accident",
        birth: birth("Christopher Reeve", 1952, 9, 25, 3, 12, 0, manhattan),
        event: event(
            1995, 5, 15, .accident, .mutualAspect, .rasi,
            anchors: [
                anchor(
                    1995, 4, 10,
                    .trine120,
                    [.jupiter, .mercury],
                    ["22Sc36", "22Pi36"],
                    .rasi,
                    ["22Sc36", "22Pi36"],
                    [
                        contact(.jupiter, "Moon", "20Sc28", .conjunction, "lagna lord"),
                        contact(.mercury, "Saturn", "23Vi57", .full, "maraka"),
                    ]
                ),
            ],
            conclusion: "Jupiter-Mercury trine activates injury markers."
        )
    )

    static let example34 = sample(
        "Ex34", "Academic distinction",
        birth: birth("Ex34 native", 1970, 4, 4, 17, 50, 0, machilipatnam),
        event: event(
            1987, 5, 28, .education, .mutualAspect, .chaturvimsamsa,
            anchors: [
                anchor(
                    1987, 5, 23,
                    .trine120,
                    [.jupiter, .saturn],
                    ["26Pi32", "26Sc32"],
                    .chaturvimsamsa,
                    ["23Li13", "23Li13"],
                    [
                        contact(.jupiter, "Jupiter", "21Ar35", .full, "9th lord"),
                    ]
                ),
            ],
            conclusion: "Jupiter-Saturn trine activates education significators in D-24."
        )
    )

    static let example35 = sample(
        "Ex35", "Experience of Self",
        birth: example1.birth,
        event: event(
            1896, 7, 17, .spiritual, .mutualAspect, .vimsamsa,
            anchors: [
                anchor(
                    1896, 7, 5,
                    .trine120,
                    [.saturn, .venus],
                    ["21Li14", "21Ge14"],
                    .vimsamsa,
                    ["4Ge50", "4Li50"],
                    [
                        contact(.saturn, "Saturn", "3Le57", .quarter, "12th lord"),
                        contact(.venus, "Mercury", "4Ar55", .full, "7th lord"),
                    ]
                ),
            ],
            conclusion: "Saturn-Venus trine activates moksha markers."
        )
    )

    static let example36 = sample(
        "Ex36", "Spiritual Experience",
        birth: example2.birth,
        event: event(
            2005, 6, 10, .spiritual, .mutualAspect, .vimsamsa,
            anchors: [
                anchor(
                    2005, 6, 25,
                    .conjunction,
                    [.saturn, .venus],
                    ["4Cn38", "4Cn38"],
                    .vimsamsa,
                    ["2Cn38", "2Cn38"],
                    [
                        contact(.saturn, "Venus", "1Li05", .threeQuarter, "12th lord"),
                        contact(.venus, "Venus", "1Li05", .threeQuarter, "12th lord"),
                    ]
                ),
            ],
            conclusion: "Saturn-Venus conjunction gives liberating experience."
        )
    )

    static let example37 = sample(
        "Ex37", "Experience of a Samadhi State",
        birth: birth("Ex37 native", 1970, 11, 4, 15, 12, 34, lucknow),
        event: event(
            2004, 5, 24, .spiritual, .mutualAspect, .vimsamsa,
            anchors: [
                anchor(
                    2004, 5, 23,
                    .trine120,
                    [.saturn, .kethu],
                    ["18Ge19", "18Li19"],
                    .vimsamsa,
                    ["6Le13", "6Ar13"],
                    [
                        contact(.saturn, "Saturn", "8Li21", .quarter, "exalted in 12th from AK"),
                        contact(.kethu, "Saturn", "8Li21", .full, "exalted in 12th from AK"),
                    ]
                ),
            ],
            conclusion: "Saturn-Ketu trine activates natal Saturn."
        )
    )

    static let example38 = sample(
        "Ex38", "Blessing of a Deity",
        birth: example37.birth,
        event: event(
            1994, 4, 21, .spiritual, .mutualAspect, .vimsamsa,
            anchors: [
                anchor(
                    1994, 4, 30,
                    .trine120,
                    [.jupiter, .sun],
                    ["17Li08", "17Ar08"],
                    .vimsamsa,
                    ["12Pi46", "12Pi46"],
                    [
                        contact(.jupiter, "Mars", "13Cn42", .half, "5th lord"),
                        contact(.jupiter, "Jupiter", "11Cn51", .half, "exalted lagna lord"),
                        contact(.sun, "Mars", "13Cn42", .half, "5th lord"),
                    ]
                ),
            ],
            conclusion: "Jupiter-Sun trine activates poorva-punya signatures."
        )
    )

    // MARK: - Rectification examples

    static let example39 = sample(
        "Ex39", "George W Bush Rectification",
        birth: birth("George W Bush", 1946, 7, 6, 7, 25, 0, newHaven),
        events: [
            event(
                "Event 1", 2000, 12, 15, .power, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        2000, 12, 11,
                        .trine240,
                        [.jupiter, .venus],
                        ["11Ta34", "11Cp34"],
                        .dasamsaJHora,
                        ["4Ge22", "4Aq22"],
                        [
                            contact(.venus, "Venus", "4Aq41", .conjunction, "5th lord in 9th for Gemini lagna"),
                            contact(.jupiter, "Venus", "4Aq41", .half, "5th lord in 9th for Gemini lagna"),
                        ]
                    ),
                ],
                conclusion: "Favors Gemini D-10 lagna."
            ),
            event(
                "Event 2", 2004, 11, 2, .power, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        2004, 11, 2,
                        .trine120,
                        [.saturn, .mercury],
                        ["4Cn32", "4Sc32"],
                        .dasamsaJHora,
                        ["14Li43", "14Aq43"],
                        [
                            contact(.saturn, "Saturn", "14Li35", .conjunction, "9th lord in 5th"),
                            contact(.mercury, "Saturn", "14Li35", .half, "9th lord in 5th"),
                        ]
                    ),
                ],
                conclusion: "Favors Gemini D-10 lagna."
            ),
            event(
                "Event 3", 1995, 1, 14, .power, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        1995, 1, 14,
                        .conjunction,
                        [.jupiter, .venus],
                        ["14Sc46", "14Sc46"],
                        .dasamsaJHora,
                        ["2Sc22", "2Sc22"],
                        [
                            contact(.jupiter, "Venus", "4Aq41", .threeQuarter, "5th lord in 9th"),
                        ]
                    ),
                ],
                conclusion: "Same signature as Event 1."
            ),
            event(
                "Event 4", 1998, 11, 3, .power, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        1998, 11, 8,
                        .trine240,
                        [.jupiter, .venus],
                        ["25Aq30", "25Li30"],
                        .dasamsaJHora,
                        ["15Li01", "15Ge01"],
                        [
                            contact(.jupiter, "Saturn", "14Li35", .conjunction, "9th lord in 5th"),
                            contact(.venus, "Saturn", "14Li35", .half, "9th lord in 5th"),
                        ]
                    ),
                ],
                conclusion: "Favors Gemini D-10 lagna."
            ),
        ],
        sourceIssue: "Rectification sample favors Gemini D-10 lagna after 7:25:20 am.",
        rectification: RectificationExpectation(
            favoredLagna: "Gemini",
            chart: .dasamsaJHora,
            window: "after 7:25:20 am",
            rationale: "D-10 power events consistently favor Gemini lagna over Cancer."
        )
    )

    static let example40 = sample(
        "Ex40", "Indira Gandhi Rectification",
        birth: birth("Indira Gandhi", 1917, 11, 19, 23, 0, 0, allahabad),
        events: [
            event(
                "Event 1", 1966, 1, 24, .power, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        1966, 2, 21,
                        .conjunction,
                        [.mars, .saturn],
                        ["25Aq33", "25Aq33"],
                        .dasamsaJHora,
                        ["15Li31", "15Li31"],
                        [
                            contact(.mars, "Jupiter", "18Ar38", .full, "9th lord for Aries lagna", orb: 3.2),
                        ]
                    ),
                    anchor(
                        1966, 2, 10,
                        .trine240,
                        [.jupiter, .sun],
                        ["29Ta03", "29Cp03"],
                        .dasamsaJHora,
                        ["9Sg34", "9Cp34"],
                        [
                            contact(.jupiter, "Saturn", "10Ar46", .half, "10th lord for Aries lagna"),
                        ]
                    ),
                ],
                conclusion: "Favors Aries D-10 lagna and birth before 10:50:20 pm."
            ),
            event(
                "Event 2", 1980, 1, 15, .power, .mutualAspect, .dasamsaJHora,
                anchors: [
                    anchor(
                        1979, 12, 15,
                        .conjunction,
                        [.jupiter, .mars],
                        ["17Le37", "17Le37"],
                        .dasamsaJHora,
                        ["26Cp14", "26Cp14"],
                        [
                            contact(.jupiter, "Mars", "25Cp05", .conjunction, "lagna lord in 10th"),
                        ]
                    ),
                    anchor(
                        1980, 1, 1,
                        .trine120,
                        [.jupiter, .sun],
                        ["17Le45", "17Sg45"],
                        .dasamsaJHora,
                        ["27Cp29", "27Sg29"],
                        [
                            contact(.jupiter, "Mars", "25Cp05", .conjunction, "lagna lord in 10th"),
                        ]
                    ),
                ],
                conclusion: "Aries D-10 lagna gives fortune in power."
            ),
            event(
                "Event 3", 1942, 3, 15, .marriage, .mutualAspect, .navamsa,
                anchors: [
                    anchor(
                        1942, 2, 22,
                        .conjunction,
                        [.saturn, .mars],
                        ["0Ta34", "0Ta34"],
                        .navamsa,
                        ["5Cp04", "5Cp04"],
                        [
                            contact(.saturn, "Rahu", "3Cn04", .full, "lagna lord for Aquarius navamsa"),
                        ]
                    ),
                ],
                conclusion: "Aquarius D-9 lagna works."
            ),
            event(
                "Event 4", 1944, 8, 20, .progeny, .mutualAspect, .saptamsa,
                anchors: [
                    anchor(
                        1944, 8, 13,
                        .conjunction,
                        [.jupiter, .venus],
                        ["11Le59", "11Le59"],
                        .saptamsa,
                        ["23Li53", "23Li53"],
                        [
                            contact(.jupiter, "Sun", "23Ar14", .full, "lagna lord for Leo saptamsa"),
                        ]
                    ),
                ],
                conclusion: "Favors Leo D-7 lagna."
            ),
            event(
                "Event 5", 1946, 12, 14, .progeny, .mutualAspect, .saptamsa,
                anchors: [
                    anchor(
                        1946, 9, 2,
                        .conjunction,
                        [.jupiter, .venus],
                        ["3Li38", "3Li38"],
                        .saptamsa,
                        ["25Li23", "25Li23"],
                        [
                            contact(.jupiter, "Sun", "23Ar14", .full, "lagna lord for Leo saptamsa"),
                        ]
                    ),
                    anchor(
                        1946, 11, 1,
                        .conjunction,
                        [.jupiter, .sun],
                        ["15Li49", "15Li49"],
                        .saptamsa,
                        ["20Cp41", "20Cp41"],
                        [
                            contact(.jupiter, "Saturn", "19Le32", .threeQuarter, "7th lord showing second child"),
                        ]
                    ),
                ],
                conclusion: "Favors Leo D-7 lagna."
            ),
        ],
        sourceIssue: "Rectified birthtime is between 10:47:20 pm and 10:50:20 pm.",
        rectification: RectificationExpectation(
            favoredLagna: "Aries D-10 / Leo D-7",
            chart: .dasamsaJHora,
            window: "between 10:47:20 pm and 10:50:20 pm",
            rationale: "D-10 power events force Aries; D-7 childbirth events force Leo while D-9 marriage stays Aquarius."
        )
    )

    static let example41 = sample(
        "Ex41", "Baba Muktananda Rectification",
        birth: birth("Baba Muktananda", 1908, 5, 16, 5, 11, 0, dharmasthala),
        event: event(
            1947, 8, 15, .spiritual, .mutualAspect, .vimsamsa,
            anchors: [
                anchor(
                    2006, 6, 25,
                    .conjunction,
                    [.saturn, .venus],
                    ["21Cn22", "21Cn22"],
                    .vimsamsa,
                    ["7Ge29", "7Ge29"],
                    [
                        contact(.saturn, "Saturn", "3Ge53", .conjunction, "alone in 12th from AK Venus", orb: 3.7),
                        contact(.venus, "Saturn", "3Ge53", .conjunction, "alone in 12th from AK Venus", orb: 3.7),
                    ]
                ),
            ],
            conclusion: "Favors Pisces D-20 lagna before 5:09:42 am."
        ),
        sourceIssue: "PDF event/anchor year mismatch retained as fixture issue.",
        rectification: RectificationExpectation(
            favoredLagna: "Pisces",
            chart: .vimsamsa,
            window: "before 5:09:42 am",
            rationale: "D-20 liberation signature requires Pisces lagna so Saturn/Venus tie to 8th/12th houses."
        )
    )
}

private extension PPTransitSamples {
    static func sample(
        _ id: String,
        _ title: String,
        birth: BirthInput,
        event: PPTransitSampleEvent,
        sourceIssue: String? = nil,
        rectification: RectificationExpectation? = nil
    ) -> PPTransitSample {
        PPTransitSample(
            id: id,
            title: title,
            birth: birth,
            events: [event],
            sourceIssue: sourceIssue,
            rectification: rectification
        )
    }

    static func sample(
        _ id: String,
        _ title: String,
        birth: BirthInput,
        events: [PPTransitSampleEvent],
        sourceIssue: String? = nil,
        rectification: RectificationExpectation? = nil
    ) -> PPTransitSample {
        PPTransitSample(
            id: id,
            title: title,
            birth: birth,
            events: events,
            sourceIssue: sourceIssue,
            rectification: rectification
        )
    }

    static func birth(
        _ name: String,
        _ year: Int,
        _ month: Int,
        _ day: Int,
        _ hour: Int,
        _ minute: Int,
        _ second: Int,
        _ place: Place
    ) -> BirthInput {
        BirthInput(
            name: name,
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute,
            second: second,
            place: place
        )
    }

    static func event(
        _ year: Int,
        _ month: Int,
        _ day: Int,
        _ eventType: EventType,
        _ principle: AnchorPrinciple,
        _ varga: DivisionalChart,
        anchors: [ExpectedAnchor],
        conclusion: String
    ) -> PPTransitSampleEvent {
        event(nil, year, month, day, eventType, principle, varga, anchors: anchors, conclusion: conclusion)
    }

    static func event(
        _ label: String?,
        _ year: Int,
        _ month: Int,
        _ day: Int,
        _ eventType: EventType,
        _ principle: AnchorPrinciple,
        _ varga: DivisionalChart,
        anchors: [ExpectedAnchor],
        conclusion: String
    ) -> PPTransitSampleEvent {
        PPTransitSampleEvent(
            label: label,
            eventMoment: Moment(year, month, day, 12, 0, 0, anchors.first?.date.place ?? machilipatnam),
            eventType: eventType,
            principle: principle,
            anchors: anchors,
            conclusion: conclusion
        )
    }

    static func anchor(
        _ year: Int,
        _ month: Int,
        _ day: Int,
        _ kind: AnchorKind,
        _ bodies: [GrahaId],
        _ rasiLongitudes: [String],
        _ varga: DivisionalChart,
        _ transitDivLongitudes: [String],
        _ contacts: [ExpectedContact]
    ) -> ExpectedAnchor {
        ExpectedAnchor(
            date: Moment(year, month, day, 12, 0, 0, machilipatnam),
            kind: kind,
            bodies: bodies,
            rasiLongitudes: rasiLongitudes,
            varga: varga,
            transitDivLongitudes: transitDivLongitudes,
            contacts: contacts
        )
    }

    static func contact(
        _ transitBody: GrahaId,
        _ natalPoint: String,
        _ natalDivLongitude: String,
        _ aspect: ParashariAspectKind,
        _ natalRole: String,
        orb: Double? = nil
    ) -> ExpectedContact {
        ExpectedContact(
            transitBody: transitBody,
            natalPoint: natalPoint,
            natalDivLongitude: natalDivLongitude,
            aspect: aspect,
            natalRole: natalRole,
            orbOverride: orb.map(Degree.init)
        )
    }
}
