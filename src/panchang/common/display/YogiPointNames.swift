public struct YogiPointNames {
    public static func displayed(code: YogiPoint.Name, with ctx: DisplayContext) -> (name: String, abbr: String) {
        switch ctx.Bodies.DisplayLanguage {
        case .English:
            return (name: nameEnglish(code), abbr: abbrEnglish(code))
        case .Tamil:
            return (name: nameTamil(code), abbr: abbrTamil(code))
        }
    }

    public static func nameEnglish(_ code: YogiPoint.Name) -> String {
        switch code {
        case .yogiPoint: return "Yogi"
        case .avayogiPoint: return "Ava Yogi"
        case .yogiSecondary: return "Yogi Secondary"
        }
    }

    public static func abbrEnglish(_ code: YogiPoint.Name) -> String {
        switch code {
        case .yogiPoint: return "Yogi"
        case .avayogiPoint: return "A. Yogi"
        case .yogiSecondary: return "Yogi2"
        }
    }

    public static func nameTamil(_ code: YogiPoint.Name) -> String {
        switch code {
        case .yogiPoint: return "யோகி"
        case .avayogiPoint: return "அவயோகி"
        case .yogiSecondary: return "யோகி2"
        }
    }

    public static func abbrTamil(_ code: YogiPoint.Name) -> String {
        switch code {
        case .yogiPoint: return "யோகி"
        case .avayogiPoint: return "அவ"
        case .yogiSecondary: return "யோகி2"
        }
    }
}
