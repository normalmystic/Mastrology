public enum HouseSystem: Int32, CaseIterable, Sendable {
	case wholeSign, 
	placidus, //default for western
    koch, //Widely used in the USA
    porphyrius, // default for vedic
    sripathi, // Placidus angular cusps with each quadrant trisected
    regiomontanus, //Similar to Placidus
    campanus, //	Old house system
    equal, //starts at asc. each house 30deg
    vehlowEqual, //asc at mid of 1st house; each house 30deg
    meridianSystem, //Starts from the Meridian (ARMC). It is used in Uranian Astrology (Meridian house system)
    horizon, //First house in the east
    polichPage,
    alcabitus,
    morinus,
    krusinskiPisa,
    gauquelinSector,
    APC
}
