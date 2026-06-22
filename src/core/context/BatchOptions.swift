import Foundation

public struct BatchOptions {
/**
     The edges of a transit returned from `TransitCalculator` will be refined to the specified resolution.
     Valid resolutions are `.year`, `.month`, `.day`, `.hour`, `.minute` and `.second`.
     */
    var transitResolution: Calendar.Component { .second }
    
    /**
     Number of concurrent calculations to execute in `IndicEphemeris.mapReduce`.
     */
    var concurrency: Int { 16 }
    
    /**
     Number of positions beyond which to parallelize.
     */
    var concurrencyThreshold: Int { 1000 }
    
    var retrogradeDefinition: FringePolicy { .covering }
    
    var transitDefinition: FringePolicy { .covering }
}