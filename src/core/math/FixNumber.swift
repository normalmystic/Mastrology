import Foundation

public enum FixNumber {

    static func withinRange(_ value: Int, lower: Int, upper: Int) -> Int
    {
 //int size = upper - lower + 1;
 //int size = upper - lower;
 //while (x > upper) x -= size;
 //while (x < lower) x += size;
        var x = value
        while (x < lower) { x += upper; }
        while (x > upper) { x -= upper; }

 //if after the above operation, x becomes less due to subtraction from upper
        if (x < lower) { x = lower; }
        
 //Trace.Assert(x >= lower && x <= upper, "Number.withinRange failed");
        return x;
    }
        
 //normalize a number within a lower and upper bounds, where lower <= x <= upper 
    static func withinRange(_ value: Double, lower: Double, upper: Double) -> Double
    {
 //double size = upper - lower + 1;
 //double size = upper - lower;
 //while (x > upper) x -= size;
 //while (x < lower) x += size;
        var x = value
        while (x < lower) { x += upper; }
        while (x > upper) { x -= upper; }

 //if after the above operation, x becomes less due to subtraction from upper
        if (x < lower) { x = lower; }
            
 //Trace.Assert(x >= lower && x <= upper, "Number.withinRange failed");
        return x;
    }
        
 //normalize a number within a lower and upper bounds, where lower < x <= upper
    static func withinRange_ExcludeLower(_ value: Int, lower: Int, upper: Int) -> Int
    {
 //double size = upper - lower + 1;
 //while (x > upper) x -= size;
 //while (x <= lower) x += size;
        var x = value
        while (x <= lower) { x += upper; }
        while (x > upper) { x -= upper; }

 //if after the above operation, x becomes less due to subtraction from upper
        if (x < lower) { x = lower; }
            
 //Trace.Assert(x >= lower && x <= upper, "Number.withinRange_ExcludeLower failed");
        return x;
    }

    static func withinRange_ExcludeLower(_ value: Double, lower: Double, upper: Double) -> Double
    {
 //double size = upper - lower + 1;
 //while (x > upper) x -= size;
 //while (x <= lower) x += size;
        var x = value
        while (x <= lower) { x += upper; }
        while (x > upper) { x -= upper; }

 //if after the above operation, x becomes less due to subtraction from upper
        if (x < lower) { x = lower; }
            
 //Trace.Assert(x >= lower && x <= upper, "Number.withinRange_ExcludeLower failed");
        return x;
    }
        
 //normalize a number within a lower and upper bounds, where lower <= x < upper
    static func withinRange_ExcludeUpper(_ value: Int, lower: Int, upper: Int) -> Int
    {
 //double size = upper - lower + 1;
 //while (x >= upper) x -= size;
 //while (x < lower) x += size;
        var x = value
        while (x < lower) { x += upper; }
        while (x >= upper) { x -= upper; }

 //if after the above operation, x becomes less due to subtraction from upper
        if (x < lower) { x = lower; }
            
 //Trace.Assert(x >= lower && x <= upper, "Number.withinRange_ExcludeUpper failed");
        return x;
    }

    static func withinRange_ExcludeUpper(_ value: Double, lower: Double, upper: Double) -> Double
    {
 //Double size = upper - lower + 1;
 //while (x >= upper) x -= size;
 //while (x < lower) x += size;
        var x = value
        while (x < lower) { x += upper }
        while (x >= upper) { x -= upper }

 //if after the above operation, x becomes less due to subtraction from upper
        if (x < lower) { x = lower }
            
 //Trace.Assert(x >= lower && x <= upper, "Number.withinRange_ExcludeUpper failed");
        return x;
    }
}