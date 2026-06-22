public enum WeekdayNames {
    public static func displayed(_ weekday: Weekday, with ctx: DisplayContext) -> String {
        switch ctx.Bodies.DisplayLanguage {
        case .English:
            return nameEnglish(weekday)
        case .Tamil:
            return nameTamil(weekday)
        }
    }

    public static func nameEnglish(_ weekday: Weekday) -> String {
        switch weekday {
        case .Sunday: return "Sunday"
        case .Monday: return "Monday"
        case .Tuesday: return "Tuesday"
        case .Wednesday: return "Wednesday"
        case .Thursday: return "Thursday"
        case .Friday: return "Friday"
        case .Saturday: return "Saturday"
        }
    }

    public static func nameTamil(_ weekday: Weekday) -> String {
        switch weekday {
        case .Sunday: return "ஞாயிற்று கிழமை"
        case .Monday: return "திங்கட் கிழமை"
        case .Tuesday: return "செவ்வாய் கிழமை"
        case .Wednesday: return "புதன் கிழமை"
        case .Thursday: return "வியாழக் கிழமை"
        case .Friday: return "வெள்ளி கிழமை"
        case .Saturday: return "சனி கிழமை"
        }
    }
}
