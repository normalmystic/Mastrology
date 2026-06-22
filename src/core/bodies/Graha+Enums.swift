public enum SpeedType: Int  {
    case eNormal = 0,
    eSlow = 3,
    eFast = 1,
    eVeryFast = 2,
    UnKnown = 5
}

public enum PlanetStatusInSign : Int {
    case NotDefined,
    Debiltated,
    Enemy,
    Neutral,
    Friend,
    Ruling,
    Exalted,
    RulingAndExalted,
    FullyExalted,
    RulingAndFullyExalted,
    FullyDebiltated
}

public enum PlanetNotableStatus : Int {
    case NotDefined,
    Debiltated,
    Exalted,
    Retrograde
}