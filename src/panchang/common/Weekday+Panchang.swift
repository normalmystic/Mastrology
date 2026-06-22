public extension Weekday {
    var panchangIndex: Int {
        self == .Sunday ? 0 : rawValue + 1
    }
}
