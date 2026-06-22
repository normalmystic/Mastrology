public protocol ZodiacRegion: Sendable {
    associatedtype idType: Sendable

    var name: String! {get}
    var abbr: String! {get}
    var code: idType {get}
}