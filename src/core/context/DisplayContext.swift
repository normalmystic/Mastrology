public struct DisplayContext: Sendable {
    public init() {}

    public var HoroscopeChartDisplayStyle = EHoroscopeChartDisplayStyle.SouthIndian;

    public var Signs =  SignDisplayOptions();
    public var Nakshatra27 =  StarDisplayOptions();

    public var Bodies =  BodiesDisplayOptions();

    public struct SignDisplayOptions: Sendable
    {
        public var DisplayLanguage = EDisplayLanguage.English;
        public var DisplayVocabularyTerms = EDisplayVocabularyTerms.TamilNadu;
    }
        
    public struct StarDisplayOptions: Sendable
    {
        public var DisplayLanguage = EDisplayLanguage.English;
        public var DisplayVocabularyTerms = EDisplayVocabularyTerms.TamilNadu;
    }
        
    public struct BodiesDisplayOptions: Sendable
    {
        public var DisplayLanguage = EDisplayLanguage.English;
        public var DisplayVocabularyTerms = EDisplayVocabularyTerms.TamilNadu;
    }
        
    public enum EHoroscopeChartDisplayStyle: Sendable
    {
        case SouthIndian,
        NorthIndian,
        WesternWheel
    }

    public enum EDisplayLanguage: Sendable
    {
        case English,
        Tamil
    }

    public enum EDisplayVocabularyTerms: Sendable
    {
        case NorthIndian,
        TamilNadu
    }
}