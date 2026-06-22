public enum GrahaStatusDisplay {
    public func getPlanetStatusInSign(status: PlanetStatusInSign, ctx: DisplayContext) -> String {
        let language = ctx.Bodies.DisplayLanguage;

        switch(language)
        {
            case .English : return PlanetStatusInSign_English(status: status)
            case .Tamil : return PlanetStatusInSign_Tamil(status: status)
        }
    }

    public func getPlanetSpeedType(type: SpeedType, ctx: DisplayContext) -> String {
        let language = ctx.Bodies.DisplayLanguage;

        switch(language)
        {
            case .English : return PlanetSpeedType_Name_English(type: type)
            case .Tamil : return PlanetSpeedType_Name_Tamil(type: type)
        }
    }

    public func getPlanetStatus(status: PlanetNotableStatus, ctx: DisplayContext) -> String {
        let language = ctx.Bodies.DisplayLanguage;

        switch(language)
        {
            case .English : return PlanetStatus_Name_English(status: status)
            case .Tamil : return PlanetStatus_Name_Tamil(status: status)
        }
    }

    public func getPlanetStatusAbbr(status: PlanetNotableStatus, ctx: DisplayContext) -> String {
        let language = ctx.Bodies.DisplayLanguage;

        switch(language)
        {
            case .English : return PlanetStatusAbbr_Name_English(status: status)
            case .Tamil : return PlanetStatusAbbr_Name_Tamil(status: status)
        }
    }

    fileprivate func PlanetStatusInSign_English(status: PlanetStatusInSign) -> String
    {
        switch (status)
        {
            case .Debiltated: return "Debiltated";
            case .Enemy: return "Enemy";
            case .Neutral: return "Normal";
            case .Friend: return "Friend";
            case .Ruling: return "Ruling";
            case .Exalted: return "Exalted";
            case .RulingAndExalted: return "Ruling And Exalted";
            case .FullyExalted: return "FullyExalted";
            case .RulingAndFullyExalted: return "Ruling And Fully Exalted";
            case .FullyDebiltated: return "Fully Debiltated";
            default: return ""
        }
    }

    fileprivate func PlanetStatusInSign_Tamil(status: PlanetStatusInSign) -> String
    {
        switch (status)
        {
            case PlanetStatusInSign.Debiltated: return "நீச்சம்";
            case PlanetStatusInSign.Enemy: return "பகை";
            case PlanetStatusInSign.Neutral: return "";
            case PlanetStatusInSign.Friend: return "நட்பு";
            case PlanetStatusInSign.Ruling: return "ஆட்சி";
            case PlanetStatusInSign.Exalted: return "உச்சம்";
            case PlanetStatusInSign.RulingAndExalted: return "ஆட்சி , உச்சம்";
            case PlanetStatusInSign.FullyExalted: return "மிக உச்சம்";
            case PlanetStatusInSign.RulingAndFullyExalted: return "ஆட்சி , மிக உச்சம்";
            case PlanetStatusInSign.FullyDebiltated: return "மிக நீச்சம்";
            default: return ""
        }
    }


    fileprivate func PlanetStatus_Name_English(status: PlanetNotableStatus)-> String { 
        switch status
        {
            case .Debiltated: return "Debiltated";
            case .Exalted: return "Exalted";
            case .Retrograde: return "Retrograde";
            default: return "Not Named"
        }
    }

    fileprivate func PlanetStatus_Name_Tamil(status: PlanetNotableStatus) -> String {
        switch status
        {
            case .Debiltated: return "நீச்சம்";
            case .Exalted: return "உச்சம்";
            case .Retrograde: return "வக்கிரம்";
            default: return "Not Named"
        }
    }

    fileprivate func PlanetStatusAbbr_Name_English(status: PlanetNotableStatus)-> String { 
        switch status
        {
            case .Debiltated: return "d";
            case .Exalted: return "e";
            case .Retrograde: return "r";
            default: return "Not Named"
        }
    }

    fileprivate func PlanetStatusAbbr_Name_Tamil(status: PlanetNotableStatus) -> String {
        switch status
        {
            case .Debiltated: return "நீ";
            case .Exalted: return "உ";
            case .Retrograde: return "வ";
            default: return "Not Named"
        }
    }

    fileprivate func PlanetSpeedType_Name_English(type: SpeedType)-> String { 
        switch type
        {
            case .eFast : return "Fast"
            case .eVeryFast : return "Very Fast"
            case .eSlow : return "Slow"
            default: return "Not Named"
        }
    }

    fileprivate func PlanetSpeedType_Name_Tamil(type: SpeedType) -> String {
        switch type
        {
            case .eFast : return "வேகம்"
            case .eVeryFast : return "மிக வேகம்"
            case .eSlow : return "மெது"
            default: return "Not Named"
        }
    }
}