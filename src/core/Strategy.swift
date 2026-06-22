public protocol Strategy {

}

public protocol CalculationStrategy : Strategy {
    func generate(for moment: Moment) -> Horoscope
}

public protocol AnalysisStrategy {
}

public protocol SearchStrategy {
}

public protocol Judgementtrategy {
}

public protocol PredictionStrategy {
}