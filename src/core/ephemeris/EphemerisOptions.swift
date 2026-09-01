import Foundation

public struct EphemerisOptions  {

    public var houseSystem: HouseSystem = .porphyrius
    public var ayanamshaType: AyanamshaType  = .lahiri 

    public var observerPosition = ObserverPosition.geocentric;

    public var planetPositionType = PlanetPositionType.True;
    public var lunarNodesPositionType = LunarNodesPositionType.mean;
        
        
    public var IncludeRefraction_WhileCalculatingBody  = false; //relavant only for apparent positions
    public var IncludeAnnualAberration_WhileCalculatingBody  = false; //relavant only for apparent positions
    public var IncludeGravitationalDeflection_WhileCalculatingBody  = false; //relavant only for apparent positions

    public var IncludeNutation_WhileCalculatingBody = false; //relavant only in "no ayanamsa"/ sayana mode
                
    public var SunrisePositionType  = SunrisePositionTypeEnum.TrueDiscCenter;

    public init() {
        
    }

}

