//
// IshtaKashtaPhala.swift
// Mastrology
//
// Ishta Phala (benefic tendency) and Kashta Phala (malefic tendency) of the
// seven grahas (Sun–Saturn), computed from Uchcha Bala and Cheshta Bala.
//
// Two distinct formula families are implemented as separate functions:
//
//   1. `ishtaKashtaPhalaBPHS` — the linear BPHS Ch.28 v.5–6 formula, also used
//      by vedaksha.  Uchcha and Cheshta Bala (virupas) are each transformed to
//      a 0…7 "Rasmi" (ray) value, then combined linearly.  Kashta is the exact
//      complement: 60 − Ishta.
//
//   2. `ishtaKashtaPhalaJHora` — the Jagannatha Hora variant, which uses the
//      geometric mean of Uchcha and Cheshta Bala (in virupas) rather than the
//      linear Rasmi transform.  Kashta is independently derived as the
//      geometric mean of the deficits (60 − Uchcha) and (60 − Cheshta), so
//      Ishta + Kashta ≠ 60 in general.  This matches the Gandhi fixture.
//
// Both functions return values in virupas on a 0…60 scale.  The caller selects
// which variant to use; JHora-specific code paths should use the JHora variant
// while general/Parashara code may use the BPHS variant.
//
// Sources:
//   • vedaksha `shadbala.rs::ishta_kashta_phala` (BPHS linear formula)
//   • vedaksha `shadbala.rs::cheshta_bala` (Sun/Moon = 30 virupas)
//   • JHora 7.4 release notes (geometric-mean Ishta/Kashta of Parasara)
//   • Gandhi fixture: tools/JHoraParityCheck/sample-data/Mahatma_Gandhi/chart.json
//

import Foundation

/// Ishta Phala and Kashta Phala result for a single graha (Sun–Saturn).
public struct IshtaKashtaPhala: Sendable, Equatable {
    /// The graha this result applies to.
    public let graha: GrahaId
    /// Benefic tendency in virupas (0…60).
    public let ishta: Double
    /// Malefic tendency in virupas (0…60).
    public let kashta: Double

    public init(graha: GrahaId, ishta: Double, kashta: Double) {
        self.graha = graha
        self.ishta = ishta
        self.kashta = kashta
    }
}

public extension DetailedShadBala {

    // MARK: - BPHS (linear) Ishta/Kashta Phala — BPHS Ch.28 vv.5–6

    /// BPHS Ishta/Kashta Phala for all seven grahas (Sun–Saturn).
    ///
    /// Formula (BPHS 28:5–6, "Rasmi" or "ray" method):
    ///
    ///   Uchcha Rasmi  = Uchcha Bala × 7 / 60      (maps 0…60 virupas → 0…7 rays)
    ///   Cheshta Rasmi = Cheshta Bala × 7 / 60     (maps 0…60 virupas → 0…7 rays)
    ///   Ishta = 5 × (Uchcha Rasmi + Cheshta Rasmi − 2), clamped to [0, 60]
    ///   Kashta = 60 − Ishta
    ///
    /// The "−2" comes from the BPHS instruction to "reduce 1 from each Rasmi"
    /// before combining.  The verse then says to multiply each by 10, sum,
    /// and take half:
    ///
    ///   Ishta = ½ × (10×(UR−1) + 10×(CR−1)) = 5×(UR + CR − 2)
    ///
    /// Kashta is the exact complement of Ishta within 60 virupas, so
    /// Ishta + Kashta = 60 always holds in this variant.
    ///
    /// Cheshta Bala source: this function calls `cheshtaBalaJHora()` to get
    /// Cheshta values for all seven planets (including Sun and Moon, which
    /// the general `cheshtaBala()` leaves as 0).  The JHora variant provides
    /// speed-based Cheshta for Sun and apogee-distance Cheshta for Moon.
    /// For the five non-luminaries, the JHora speed-normalized values are
    /// used.  If a strict BPHS-only path is needed (using the classical
    /// Seeghrochcha-based Cheshta for Mars–Saturn and 30 for Sun/Moon),
    /// a future variant could call `cheshtaBala()` and fill Sun/Moon with 30.
    ///
    /// Sources:
    ///   • BPHS, Chapter 28, verses 5–6
    ///   • vedaksha `shadbala.rs::ishta_kashta_phala` (same linear formula)
    ///   • PanchangBodh Ishta Phala calculator description
    ///     (https://panchangbodh.com/ishta-phala-calculator)
    func ishtaKashtaPhalaBPHS() -> [IshtaKashtaPhala] {
        let ub = uchchaBala()
        let cb = cheshtaBalaJHora()
        return GrahaId.classicalSeven.map { graha in
            let ur = (ub[graha] ?? 0) * 7.0 / 60.0
            let cr = (cb[graha] ?? 0) * 7.0 / 60.0
            let ishta = (5.0 * (ur + cr - 2.0)).clamped(to: 0...60)
            let kashta = 60.0 - ishta
            return IshtaKashtaPhala(
                graha: graha,
                ishta: Self.round2(ishta),
                kashta: Self.round2(kashta)
            )
        }
    }

    // MARK: - JHora (geometric mean) Ishta/Kashta Phala

    /// JHora-compatible Ishta/Kashta Phala for all seven grahas (Sun–Saturn).
    ///
    /// JHora uses the geometric mean of Uchcha Bala and Cheshta Bala (both
    /// in virupas, 0…60) rather than the linear Rasmi transform used by the
    /// BPHS variant above:
    ///
    ///   Ishta = √(Uchcha Bala × Cheshta Bala)
    ///   Kashta = √((60 − Uchcha Bala) × (60 − Cheshta Bala))
    ///
    /// The geometric mean has a natural interpretation: a planet's benefic
    /// capacity (Ishta) is high only when BOTH exaltation strength AND
    /// motional strength are high — a planet that is well-exalted but
    /// combust/retrograde will have moderate Ishta, not high.  Similarly,
    /// Kashta is high only when both deficits are large.
    ///
    /// Because Kashta is derived independently from the deficits (not as
    /// 60 − Ishta), Ishta + Kashta ≠ 60 in general.  This matches the
    /// Gandhi fixture, where the sums range from ~45 to ~58.
    ///
    /// Cheshta Bala source: `cheshtaBalaJHora()` — the JHora-specific
    /// speed-normalized variant for Sun/Mars/Mercury/Jupiter/Venus/Saturn
    /// and the apogee-distance method for Moon.  See the doc comment on
    /// `cheshtaBalaJHora()` for the derivation of the per-planet
    /// normalization constants.
    ///
    /// Uchcha Bala source: the existing `uchchaBala()` in DetailedShadBala,
    /// which computes (planet's distance from debilitation point) / 3,
    /// giving 0 at debilitation and 60 at exaltation.
    ///
    /// Sources:
    ///   • JHora 7.4 Gandhi fixture: chart.json ishta_phala/kashta_phala
    ///   • AstroSight Ishta/Kashta description (geometric mean formula)
    ///     (https://astrosight.ai/predictions/unlocking-destiny-ishta-kashta-phala-calculation)
    ///   • PanchangBodh: "Ishta Phala = √(Uccha Bala × Chesta Bala)"
    ///     (https://panchangbodh.com/ishta-phala-calculator)
    ///   • The Art of Vedic Astrology: Ishta/Kashta description
    ///     (https://www.theartofvedicastrology.com/?page_id=443)
    ///
    /// Verification: all seven planets match the Gandhi fixture to within
    /// 0.05 virupas (see IshtaKashtaAvasthaGoldenTests.swift).
    func ishtaKashtaPhalaJHora() -> [IshtaKashtaPhala] {
        let ub = uchchaBala()
        let cb = cheshtaBalaJHora()

        return GrahaId.classicalSeven.map { graha in
            let u = ub[graha] ?? 0
            let c = cb[graha] ?? 0
            // Geometric mean: high only when both factors are high.
            let ishta = (u * c).squareRoot()
            // Kashta from deficits: high only when both deficits are large.
            let kashta = ((60.0 - u) * (60.0 - c)).squareRoot()
            return IshtaKashtaPhala(
                graha: graha,
                ishta: Self.round2(ishta),
                kashta: Self.round2(kashta)
            )
        }
    }

    // MARK: - Convenience: single-planet lookup

    /// BPHS Ishta/Kashta for a single graha.
    func ishtaKashtaPhalaBPHS(planet: GrahaId) -> IshtaKashtaPhala {
        ishtaKashtaPhalaBPHS().first { $0.graha == planet } ?? IshtaKashtaPhala(graha: planet, ishta: 0, kashta: 60)
    }

    /// JHora Ishta/Kashta for a single graha.
    func ishtaKashtaPhalaJHora(planet: GrahaId) -> IshtaKashtaPhala {
        ishtaKashtaPhalaJHora().first { $0.graha == planet } ?? IshtaKashtaPhala(graha: planet, ishta: 0, kashta: 60)
    }
}
