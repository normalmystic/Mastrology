# Parashara Dasa Systems

This folder contains the Parashara/Vedic dasa engines and their documentation.

## Public surface

There is a single chart-level entry point:

```swift
let timeline = try chart.dasa(.vimsottari) // any DasaId
```

- `VedicChart.dasa(_:)` returns a `DasaTimeline` for any `DasaId`. Passing `nil`
 uses the chart's configured `selectedDasa`.
- Every routable id is a case of `DasaId` (per-domain nested enums `Graha` / `Rasi` /
 `Annual` / `Nakshatra` / `Karaka` / `Special`). `DasaId.native` lists the
 JHora golden-validated set; `DasaId.addedNewly` lists the traditional 
 engines (the `*New` ids), and `DasaId.allCases` is the union of the two. Static
 convenience members exist for each id (e.g. `DasaId.vimsottari`, `DasaId.narayana`,
 `DasaId.narayanaNew`, `DasaId.sudarsanaChakra`).
- `DasaSystem.route(for:)` maps each `DasaId` to its engine; `DasaSystem.supportedDasaIds`
 is `DasaId.native` (the JHora-mirrored set). The `DasaId.addedNewly` ids are also
 routable through `chart.dasa(_:)` but are not part of the JHora-mirrored manifest.

`sudarsana_chakra` is routed like every other dasa (`chart.dasa(.sudarsanaChakra)`);
its chakra arguments (cycles, years-from-dob, depth, sidereal/tropical) come from
`VedicCalculationOptions.DasaCalcOptions.sudarsanaChakra`, and it emits tuple lords.

## Per-Dasa Index (routed via `chart.dasa(_:)`)

### Nakshatra / panchang-seeded

- `vimsottari`: [Vimsottari](nakshatra-dasa/Vimsottari.md)
- `rasi_bhukthi_vimsottari`: [RasiBhukthiVimsottari](misc-dasa/RasiBhukthiVimsottari.md)
- `ashtottari`: [Ashtottari](nakshatra-dasa/Ashtottari.md)
- `yogini`: [Yogini](nakshatra-dasa/Yogini.md)
- `shodasottari`: [Shodashottari](nakshatra-dasa/Shodashottari.md)
- `dwadasottari`: [Dwadashottari](nakshatra-dasa/Dwadashottari.md)
- `dwisatpathi`: [Dwisatpathi](nakshatra-dasa/Dwisatpathi.md)
- `panchottari`: [Panchottari](nakshatra-dasa/Panchottari.md)
- `satabdika`: [Satabdika](nakshatra-dasa/Satabdika.md)
- `chaturaaseeti_sama`: [ChaturaaseetiSama](nakshatra-dasa/ChaturaaseetiSama.md)
- `shashtisama`: [Shashtisama](nakshatra-dasa/Shashtisama.md)
- `shattrimsa_sama`: [ShattrimsaSama](nakshatra-dasa/ShattrimsaSama.md)
- `yoga_vimsottari`: [YogaVimsottari](nakshatra-dasa/YogaVimsottari.md)
- `tithi_ashtottari`: [TithiAshtottari](nakshatra-dasa/TithiAshtottari.md)
- `tithi_yogini`: [TithiYogini](nakshatra-dasa/TithiYogini.md)
- `karana_chaturaaseethi_sama`: [KaranaChaturaaseethiSama](nakshatra-dasa/KaranaChaturaaseethiSama.md)
- `saptharishi_nakshathra`: [SaptharishiNakshathra](planet-dasa/SaptharishiNakshathra.md)
- `vimsottari_advanced`: [VimsottariAdvanced](nakshatra-dasa/VimsottariAdvanced.md)

### Planet / graha

- `naisargika`: [Naisargika](planet-dasa/Naisargika.md)
- `naisargika_graha_sp`: [NaisargikaGrahaSP](planet-dasa/NaisargikaGrahaSP.md)
- `moola`: [Moola](planet-dasa/Moola.md)
- `karaka_kendradi_graha`: [KarakaKendradiGraha](planet-dasa/KarakaKendradiGraha.md)
- `tara`: [Tara](planet-dasa/Tara.md)
- `buddhi_gathi`: [BuddhiGathi](planet-dasa/BuddhiGathi.md)
- `kaala`: [Kaala](misc-dasa/Kaala.md)
- `aayu`: [Aayu](misc-dasa/Aayu.md)
- `pinda_aayu`: [PindaAayu](misc-dasa/PindaAayu.md)
- `nisarga_aayu`: [NisargaAayu](misc-dasa/NisargaAayu.md)
- `amsa_aayu`: [AmsaAayu](misc-dasa/AmsaAayu.md)
- `rashmi`: [Rashmi](misc-dasa/Rashmi.md)
- `patyayini`: [Patyayini](misc-dasa/Patyayini.md)
- `karaka`: [Karaka](misc-dasa/Karaka.md)
- `panchasvara`: [Panchasvara](misc-dasa/Panchasvara.md)
- `ashtaka_varga_planet`: [AshtakaVargaPlanet](rasi-dasa-jhora/AshtakaVargaPlanet.md)
- `ashtaka_varga_pinda`: [AshtakaVargaPinda](rasi-dasa-jhora/AshtakaVargaPinda.md)

### Annual (varsha)

- `mudda`: [Mudda](misc-dasa/Mudda.md)
- `varsha_vimsottari`: [VarshaVimsottari](misc-dasa/VarshaVimsottari.md)
- `varsha_narayana`: [VarshaNarayana](rasi-dasa-jhora/VarshaNarayana.md)

### Rasi / sign

- `narayana`: [Narayana](rasi-dasa-jhora/Narayana.md)
- `narayana_sama`: `NarayanaSamaDasa`
- `lagna_kendraadhi`: [LagnaKendraadhi](rasi-dasa-jhora/LagnaKendraadhi.md)
- `karaka_kendraadhi`: [KarakaKendraadhi](rasi-dasa-jhora/KarakaKendraadhi.md)
- `sudasa`: [Sudasa](rasi-dasa-jhora/Sudasa.md)
- `drig`: [Drig](rasi-dasa-jhora/Drig.md)
- `niryaana`: [Niryaana](rasi-dasa-jhora/Niryaana.md)
- `nirayaana_shoola`: `NirayaanaShoolaDasa`
- `shoola`: [Shoola](rasi-dasa-jhora/Shoola.md)
- `chara`: [Chara](rasi-dasa-jhora/Chara.md)
- `lagnamsaka`: [Lagnamsaka](rasi-dasa-jhora/Lagnamsaka.md)
- `padhanadhamsa`: [Padhanadhamsa](rasi-dasa-jhora/Padhanadhamsa.md)
- `mandooka`: [Mandooka](rasi-dasa-jhora/Mandooka.md)
- `sthira`: [Sthira](rasi-dasa-jhora/Sthira.md)
- `tara_lagna`: [TaraLagna](rasi-dasa-jhora/TaraLagna.md)
- `brahma`: [Brahma](rasi-dasa-jhora/Brahma.md)
- `varnada`: [Varnada](rasi-dasa-jhora/Varnada.md)
- `yogardha`: [Yogardha](rasi-dasa-jhora/Yogardha.md)
- `navamsa`: [Navamsa](rasi-dasa-jhora/Navamsa.md)
- `paryaaya`: [Paryaaya](rasi-dasa-jhora/Paryaaya.md)
- `trikona`: [Trikona](rasi-dasa-jhora/Trikona.md)
- `naisargika_rasi`: `NaisargikaRasiDasa`
- `su`: `SuDasa`
- `kalachakra`: [Kalachakra](rasi-dasa-jhora/Kalachakra.md)
- `chakra`: [Chakra](rasi-dasa-jhora/Chakra.md)
- `sandhya`: [Sandhya](rasi-dasa-jhora/Sandhya.md)
- `pachaka`: [Pachaka](rasi-dasa-jhora/Pachaka.md)
- `raashiyanka`: [Raashiyanka](rasi-dasa-jhora/Raashiyanka.md)
- `ashtaka_varga_sign`: [AshtakaVargaSign](rasi-dasa-jhora/AshtakaVargaSign.md)
- `chathurvidha_lagna_utthara`: [ChathurvidhaLagnaUtthara](rasi-dasa-jhora/ChathurvidhaLagnaUtthara.md)
- `chathurvidha_kendra_utthara`: [ChathurvidhaKendraUtthara](rasi-dasa-jhora/ChathurvidhaKendraUtthara.md)
- `chathurvidha_trikona_utthara`: [ChathurvidhaTrikonaUtthara](rasi-dasa-jhora/ChathurvidhaTrikonaUtthara.md)
- `chathurvidha_dasha_utthara`: [ChathurvidhaDashaUtthara](rasi-dasa-jhora/ChathurvidhaDashaUtthara.md)

### Special (tuple-lord)

- `sudarsana_chakra`: [SudarsanaChakra](rasi-dasa-jhora/SudarsanaChakra.md)

## Traditional engines (`DasaId.addedNewly`)

These are traditional implementations that match the traditional reference rather than a JHora
golden. They carry a `*New` id so they sit alongside their JHora namesakes, are
routable through `chart.dasa(_:)`, and live in `DasaId.addedNewly` (disjoint from
`DasaId.native`, so they need no golden fixture). The concrete `[DasaEntry]` shape
is still available by constructing the engine type directly.

| Routed id | Engine type | Page |
|-----------|-------------|------|
| `.narayanaNew` | `NarayanaDasaNew` (subclass of `NarayanaDasa`) | [Narayana](../../jaimini/rasi-dasa/Narayana.md) |
| `.charaNew` | `CharaDasa` | [Chara](../../jaimini/rasi-dasa/Chara.md) |
| `.drigNew` | `DrigDasa` | [Drig](../../jaimini/rasi-dasa/Drig.md) |
| `.shoolaNew` | `ShoolaDasa` | [Shoola](../../jaimini/rasi-dasa/Shoola.md) |
| `.mandookaNew` | `MandookaDasa` | [Mandooka](../../jaimini/rasi-dasa/Mandooka.md) |
| `.navamsaNew` | `NavamsaDasa` | [Navamsa](../../jaimini/rasi-dasa/Navamsa.md) |
| `.trikonaNew` | `TrikonaDasa` | [Trikona](../../jaimini/rasi-dasa/Trikona.md) |
| `.lagnaKendradiNew` | `LagnaKendradiDasa` | [LagnaKendradi](../../jaimini/rasi-dasa/LagnaKendradi.md) |
| `.kalachakraNew` | `KalachakraDasa` (maha-only) | [Kalachakra](special-dasa/Kalachakra.md) |
| `.sudarshanaChakraNew` | `SudarshanaChakraDasa` (chart-based three-wheel) | [SudarshanaChakra](special-dasa/SudarshanaChakra.md) |
| `.naisargikaGrahaNew` | `NaisargikaGrahaDasaNew` (subclass of `NaisargikaGrahaDasa`) | [NaisargikaGraha](planet-dasa/NaisargikaGraha.md) |

## Overlap notes

- Routed `niryaana` and routed `nirayaana_shoola` are both reachable; they model
 the same Niryaana Shoola idea in different output shapes.
- `karaka_kendraadhi` is a rasi dasa; `karaka_kendradi_graha` is a planet dasa.
 Related by name, not interchangeable.
- `kalachakra` (routed wave) and `KalachakraDasa`, and likewise Sudarsana Chakra,
 have separate pages because their progressions/output differ.

## Implementation map

- `nakshatra-dasa/`: nakshatra/panchang-seeded graha engines.
- `planet-dasa/`: planet/graha engines.
- `misc-dasa/`: aayu, annual, karaka, panchasvara, patyayini, rashmi, kaala, rasi-bhukthi.
- `rasi-dasa-jhora/`: rasi/chakra engines.
- `special-dasa/`: Kalachakra and Sudarshana Chakra reference pages.
- `common/support/`: shared calendar/seed helpers.
