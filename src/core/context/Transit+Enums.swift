
/**
 Planets, especially outer planets have a peculiar retrograde motion where it sometimes briefly reverses course at the fringes of its retrograde period. This enum speficied various schemes to deal with these fragments.
 - `strict`: treat every contiguous interval of negative speed as a separate retrograde interval.
 - `covering`: merge fringe retrogrates into a maximal covering interval. This is the default.
 - `longest`: ignore the fringe retrogrades and just return the longest contiguous segment.
 */
public enum FringePolicy: Int {
    case strict = 0, covering, largest
}