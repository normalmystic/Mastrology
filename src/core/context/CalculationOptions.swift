public class CalculationOptions: @unchecked Sendable {
    public var SunTimings = SunTimingsCalcOptions();

 // ----> Epmeris Options
    public var observerPosition  = ObserverPosition.geocentric;
    public var ayanamsaType  = AyanamshaType.lahiri;

    public var houses  =  HouseCalcOptions();
    public var bodies  =  BodiesCalcOptions();
 // <---- Epmeris Options

    internal func toEphemerisOptions() -> EphemerisOptions
    {
 //use only properties used by ephemeris
        var options = EphemerisOptions()
        
        options.observerPosition = self.observerPosition
        options.ayanamshaType = self.ayanamsaType
            
        options.planetPositionType = self.bodies.planetPositionType
        options.lunarNodesPositionType = self.bodies.lunarNodesPositionType
        options.IncludeNutation_WhileCalculatingBody = self.bodies.IncludeNutation_WhileCalculating
        options.IncludeRefraction_WhileCalculatingBody = self.bodies.IncludeRefraction_WhileCalculating
        options.IncludeAnnualAberration_WhileCalculatingBody = self.bodies.IncludeAnnualAberration_WhileCalculating
        options.IncludeGravitationalDeflection_WhileCalculatingBody = self.bodies.IncludeGravitationalDeflection_WhileCalculating
            
        options.houseSystem = self.houses.houseSystemForCusps
        options.SunrisePositionType = self.bodies.SunrisePositionType

        return options;
    }
    
    
    public struct BodiesCalcOptions
    {            
        public var planetPositionType  = PlanetPositionType.True;
        public var lunarNodesPositionType  = LunarNodesPositionType.True;

        public var IncludeRefraction_WhileCalculating  = false; //relavant only for apparent positions
        public var IncludeAnnualAberration_WhileCalculating  = true; //relavant only for apparent positions
        public var IncludeGravitationalDeflection_WhileCalculating  = true; //relavant only for apparent positions

        public var IncludeNutation_WhileCalculating  = true; //relavant only in "no ayanamsa"/ sayana mode
            
        public var SunrisePositionType  = SunrisePositionTypeEnum.TrueDiscCenter;

    }

    public struct HouseCalcOptions
    {
        public var houseSystemForCusps  = HouseSystem.porphyrius;

        public var houseCalculationType = HouseCalculationType.SignOffsetFromLagna;

        public var cuspPositionForHouseCalc  = CuspPositionForHouseCalc.CuspAsHouseMiddle;
    }
    
    public struct SunTimingsCalcOptions
    {
        public var HoraType  = EVedicDayDivisionType.localMeanTime;
        public var KalaType  = EVedicDayDivisionType.Sunriset;

        public init(
            HoraType: EVedicDayDivisionType = .localMeanTime,
            KalaType: EVedicDayDivisionType = .Sunriset
        ) {
            self.HoraType = HoraType
            self.KalaType = KalaType
        }
        
    }

    public enum EVedicDayDivisionType
    {
        case Sunriset, //"Day split into equal parts"
        SunrisetEqual, //"Daytime and Nighttime split into equal parts"
        SunrisetLocalHour, //"Sunrise/sunset local-hour fields split into equal parts"
        localMeanTime //"Day (Local Mean Time) split into equal parts"
    }

}