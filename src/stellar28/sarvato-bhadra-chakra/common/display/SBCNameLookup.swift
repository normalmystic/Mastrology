
public enum SBCNameLookup {
    public static func vedhaName(_ vedha: VedhaType) -> String {
        switch vedha {
        case .front: return "Front"
        case .left: return "Left"
        case .right: return "Right"
        case .none: return ""
        }
    }
}

public extension VedhaType {
    var sbcDisplayName: String {
        SBCNameLookup.vedhaName(self)
    }
}
