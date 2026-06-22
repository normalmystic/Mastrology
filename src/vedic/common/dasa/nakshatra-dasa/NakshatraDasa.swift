
public protocol NakshatraDasa: Dasa {
    var dasaLords: NakshatraDasaLordCycle { get }

    func getStartBody() -> (any Graha)?
    func lordOfNakshatra(_ star: Nakshatra27) -> GrahaId
    func MahaDasa(cycle: Int) -> [DasaEntry]
}

public extension NakshatraDasa {
 /// Builds abstract timeline entries. The returned offsets are dasa-years from
 /// the chart seed moment, not calendar dates.
    func MahaDasa(cycle: Int = 0) -> [DasaEntry] {
        guard let seed = getStartBody()?.longi else { return [] }

        return NakshatraDasaTimeline(lords: dasaLords)
            .mahaDasaFromNakshatra(
                seed: seed,
                dasa: self,
                nakshatraOffset: 1,
                cycle: cycle,
                lordOfNakshatra: { lordOfNakshatra(Nakshatra27($0)) }
            )
    }

    func AntarDasa(_ parent: DasaEntry) -> [DasaEntry] {
        NakshatraDasaTimeline(lords: dasaLords).antarDasa(of: parent)
    }

    func getRemainingPeriod(_ moment: Moment, _ entry: DasaEntry, yearHelper: AstroYearHelper) -> DasaRemainingPeriod? {
        entry.remainingPeriod(from: moment, yearHelper: yearHelper)
    }

    func DasaLengthInYears() -> Double {
        dasaLords.totalLength
    }

    func numberOfDasaItems() -> Int {
        dasaLords.count
    }

    func lengthOfDasa(_ graha: GrahaId) -> Double {
        dasaLords.length(of: graha)
    }
}
