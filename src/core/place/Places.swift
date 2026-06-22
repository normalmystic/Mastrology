public enum Places {
    public static nonisolated(unsafe) let Tamil = TamilPlaces();
    public static var defaultPlace: Place { Tamil.Trichy }

    public struct TamilPlaces
    {
        public let Trichy = Place("திருச்சி", longitude: "78.41", latitude: "10.49");
        public let Namakkal = Place("நாமக்கல்", longitude: "78.10", latitude: "11.14");
        public let Salem = Place("சேலம்", longitude: "73.55", latitude: "15.42");
    }
}