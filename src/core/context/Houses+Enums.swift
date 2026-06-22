public enum HouseCalculationType : Int {
    case PadaOffsetFromLagna,
    SignOffsetFromLagna,
    WholeSignFromLagna,
 //PadaOffsetFromGraha,
 //SignOffsetFromGraha,
 //WholeSignFromGraha, 
    UsingZodiacCuspalPoints
}


public enum CuspPositionForHouseCalc
{
    case CuspAsHouseStart,
    CuspAsHouseMiddle
}