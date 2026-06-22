public struct GlobalSolarEclipseData
{
    public var Solar_Eclipse_Maximum: Moment!
    public var Local_Apparent_Time: Moment!

    public var Eclipse_Begins: Moment!
    public var Eclipse_Ends: Moment!
    public var Eclipse_Totality_Begins: Moment!
    public var Eclipse_Totality_Ends: Moment!
    public var Eclipse_Centerline_Begins: Moment!
    public var Eclipse_Centerline_Ends: Moment!
}

public struct LocalSolarEclipseData
{
    public var Solar_Eclipse_Maximum: Moment!

    public var Eclipse_1st_Contact: Moment!
    public var Eclipse_2nd_Contact: Moment!
    public var Eclipse_3rd_Contact: Moment!
    public var Eclipse_4th_Contact: Moment!

    public var fraction_of_solar_disc_covered_by_moon: Double = 0
}

public struct LocalLunarEclipseData
{
    public var Lunar_Eclipse_Maximum: Moment!

    public var Partial_Phase_Begins: Moment!
    public var Partial_Phase_Ends: Moment!
    public var Eclipse_Totality_Begins: Moment!
    public var Eclipse_Totality_Ends: Moment!
    public var Penumbral_Phase_Begins: Moment!
    public var Penumbral_Phase_Ends: Moment!
}

public struct GlobalLunarEclipseData
{
    public var Lunar_Eclipse_Maximum: Moment!

    public var Partial_Phase_Begins: Moment!
    public var Partial_Phase_Ends: Moment!
    public var Eclipse_Totality_Begins: Moment!
    public var Eclipse_Totality_Ends: Moment!
    public var Penumbral_Phase_Begins: Moment!
    public var Penumbral_Phase_Ends: Moment!
}