public struct AyanamsaNames {

    func getName(type: AyanamshaType, ctx: DisplayContext) -> String {
        let language = ctx.Bodies.DisplayLanguage;

        switch(language)
        {
            case .English : return AyanamsaType_Name_English(type: type)
            case .Tamil : return AyanamsaType_Name_Tamil(type: type)
        }
    }

    func AyanamsaType_Name_English(type: AyanamshaType)-> String { 
        switch type
        {
            case .lahiri : return "Lahiri"
            case .trueLahiri : return "True Lahiri"
            case .krishnamurti : return "K.P."
            case .jagannatha : return "Jagannatha"
            default: return "Not Named"
        }
    }

    func AyanamsaType_Name_Tamil(type: AyanamshaType) -> String {
        switch type
        {
            case .lahiri : return "லகிரி"
            case .trueLahiri : return "True Lahiri"
            case .krishnamurti : return "கே.பி."
            default: return "Not Named"
        }
    }
}