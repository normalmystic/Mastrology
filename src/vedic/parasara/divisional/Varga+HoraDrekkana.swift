
/// D-2 and D-3 varga families. These are separated because they have the most
/// named variants and their rules are not simple equal-part progression.
extension Varga {
 /// Parasara-style Hora predicate: odd signs give the first half to the Sun,
 /// even signs give the second half to the Sun.
    private static func horaSunOddEven(sign: Int, offset: Double) -> Bool {
        let p = part(offset: offset, divisions: 2)
        return isOdd(sign) ? (p == 1) : (p != 1)
    }

 /// Jagannath Hora compares this day/night grouping against the ordinary
 /// odd/even Hora grouping.
    static func isDaySign(_ sign: Int) -> Bool {
        switch sign {
        case leo, virgo, libra, scorpio, aquarius, pisces:
            return true
        default:
            return false
        }
    }

 /// Day-sign Hora predicate: day signs give the first half to the Sun,
 /// night signs give the second half to the Sun.
    private static func horaSunDayNight(sign: Int, offset: Double) -> Bool {
        let p = part(offset: offset, divisions: 2)
        return isDaySign(sign) ? (p == 1) : (p != 1)
    }

 /// Kashinath Hora maps the two halves through fixed day/night sign tables
 /// instead of only Leo/Cancer.
    static func horaKashinath(sign: Int, offset: Double) -> Int {
 // Index 0 is unused so source sign numbers can address the table
 // directly.
        let daySigns = [0, 8, 7, 6, 5, 5, 6, 7, 8, 12, 11, 11, 12]
        let nightSigns = [0, 1, 2, 3, 4, 4, 3, 2, 1, 9, 10, 10, 9]
        return horaSunOddEven(sign: sign, offset: offset) ? daySigns[sign] : nightSigns[sign]
    }

 /// Parasara Hora collapses every sign-half to Sun's Leo or Moon's Cancer.
    static func horaParasara(sign: Int, offset: Double) -> Int {
        horaSunOddEven(sign: sign, offset: offset) ? leo : cancer
    }

 /// Jagannath Hora keeps the source sign unless the odd/even Hora predicate
 /// disagrees with the day/night predicate; disagreement flips to the 7th.
    static func horaJagannath(sign: Int, offset: Double) -> Int {
        let oddEven = horaSunOddEven(sign: sign, offset: offset)
        let dayNight = horaSunDayNight(sign: sign, offset: offset)
        return dayNight != oddEven ? add(sign, 7) : sign
    }

 /// Parasara Drekkana: the three decanates go to the same, 5th, and 9th sign
 /// from the source sign.
    static func drekkanaParasara(sign: Int, offset: Double, divisions: Int) -> Int {
        let offsets = [9, 1, 5, 9]
        let p = part(offset: offset, divisions: divisions)
        return add(sign, offsets[p % 3])
    }

 /// Jagannath Drekkana first chooses a movable/fixed/dual start based on the
 /// source sign, then assigns the three parts by trinal hops from that start.
    static func drekkanaJagannath(sign: Int, offset: Double) -> Int {
        let moveable: Int
 // Choose the first Drekkana sign by source-sign modality, then apply
 // trinal hops for the occupied third.
        switch sign % 3 {
        case 1: moveable = add(sign, 1)
        case 2: moveable = add(sign, 9)
        default: moveable = add(sign, 5)
        }
        switch part(offset: offset, divisions: 3) {
        case 1: return add(moveable, 1)
        case 2: return add(moveable, 5)
        default: return add(moveable, 9)
        }
    }

 /// Somnath Drekkana groups odd/even signs into pairs. Odd signs count
 /// forward through each pair's three parts; even signs count backward.
    static func drekkanaSomnath(sign: Int, offset: Double) -> Int {
        let mod = sign % 2
        let p = part(offset: offset, divisions: 3)
        var base = sign
 // Odd/even signs are paired; even signs borrow the previous odd sign's
 // pair index and count in reverse.
        if mod == 0 { base -= 1 }
        base = (base - 1) / 2
        let numDone = base * 3
        return mod == 1 ? add(aries, numDone + p) : addReverse(aries, numDone + p + 1)
    }
}
