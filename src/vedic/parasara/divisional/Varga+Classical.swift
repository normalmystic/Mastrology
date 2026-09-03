
/// Classical one-off varga formulas from D-4 through D-150.
///
/// Equal/progression charts still delegate to `Varga.regular` in
/// `DivisionalChart`; this file contains the families where the starting sign,
/// direction, or ruler sequence changes by source sign.
extension Varga {
 /// D-4 Chaturthamsa starts each quarter at kendra offsets from the source
 /// sign: 1st, 4th, 7th, 10th.
    static func chaturthamsa(sign: Int, offset: Double, divisions: Int) -> Int {
 // The extra leading 10 lets `p % 4` select the right inclusive offset
 // for parts 1...4 without subtracting 1 from `p`.
        let offsets = [10, 1, 4, 7, 10]
        let p = part(offset: offset, divisions: divisions)
        return add(sign, offsets[p % 4])
    }

 /// D-5 Panchamsa uses fixed odd/even sign tables rather than counting from
 /// the source sign.
    static func panchamsa(sign: Int, offset: Double) -> Int {
 // Odd and even signs use different deity/sign sequences, so this chart
 // is table-driven rather than counted from the source sign.
        let odd = [aries, aquarius, sagittarius, gemini, libra]
        let even = [taurus, virgo, pisces, capricorn, scorpio]
        let p = part(offset: offset, divisions: 5)
        return sign % 2 == 1 ? odd[p - 1] : even[p - 1]
    }

 /// D-6 Shashthamsa counts from Aries for odd signs and Libra for even signs.
    static func shashthamsa(sign: Int, offset: Double, divisions: Int) -> Int {
        let base = sign % 2 == 1 ? aries : libra
        return add(base, part(offset: offset, divisions: divisions))
    }

 /// D-7 Saptamsa counts from the source sign for odd signs and from the 7th
 /// sign for even signs.
    static func saptamsa(sign: Int, offset: Double, divisions: Int) -> Int {
        let p = part(offset: offset, divisions: divisions)
        var zh = sign
 // Even signs begin counting from the 7th sign; odd signs count from
 // themselves.
        if !isOdd(zh) { zh = add(zh, 7) }
        return add(zh, p)
    }

 /// Generic JHora/P.V.R. parivritti even-sign reversal: the zodiac sequence
 /// advances continuously across pairs of source signs, while amsa order is
 /// reversed within every even sign.
    static func jhoraEvenSignReversal(sign: Int, offset: Double, divisions: Int) -> Int {
        let zeroBasedSign = sign - 1
        let zeroBasedPart = part(offset: offset, divisions: divisions) - 1
        let pairBase = (zeroBasedSign / 2) * divisions * 2
        let sequenceIndex = zeroBasedSign.isMultiple(of: 2)
            ? pairBase + zeroBasedPart
            : pairBase + divisions * 2 - zeroBasedPart - 1
        return sequenceIndex % 12 + 1
    }

    static func jhoraSourceSignReversal(sign: Int, offset: Double, divisions: Int, evenStart: Int) -> Int {
        let p = part(offset: offset, divisions: divisions)
        if isOdd(sign) {
            return add(sign, p)
        }
        return addReverse(addReverse(sign, evenStart), p)
    }

 /// JHora/P.V.R. D-24 keeps the Leo/Cancer bases but reverses the even-sign
 /// sequence from Cancer.
    static func chaturvimsamsaJHora(sign: Int, offset: Double, divisions: Int) -> Int {
        let p = part(offset: offset, divisions: divisions)
        if isOdd(sign) {
            return add(leo, p)
        }
        return addReverse(cancer, p)
    }

 /// Raman D-8 starts from Aries, Leo, or Sagittarius according to source-sign
 /// modality (`sign % 3`).
    static func ashtamsaRaman(sign: Int, offset: Double) -> Int {
        let start: Int
        switch sign % 3 {
        case 1: start = aries
        case 2: start = leo
        default: start = sagittarius
        }
        return add(start, part(offset: offset, divisions: 8))
    }

 /// D-10 Dasamsa counts from the source sign for odd signs and from the 9th
 /// for even signs.
    static func dasamsa(sign: Int, offset: Double, divisions: Int) -> Int {
        let offsets = [9, 1]
        let firstHop = add(sign, offsets[sign % 2])
        return add(firstHop, part(offset: offset, divisions: divisions))
    }

 /// P.V.R./JHora author-recommended D-10: odd signs count forward from the
 /// source sign; even signs start from the reverse 9th sign and count backward.
    static func dasamsaJHora(sign: Int, offset: Double) -> Int {
        jhoraSourceSignReversal(sign: sign, offset: offset, divisions: 10, evenStart: 9)
    }

 /// Rath D-11 reverses the source sign's distance from Aries before counting
 /// forward by the occupied eleventh part.
    static func rudramsa(sign: Int, offset: Double) -> Int {
        let diff = numHousesBetween(aries, sign)
        let start = addReverse(aries, diff)
        return add(start, part(offset: offset, divisions: 11))
    }

 /// Raman D-11 starts at the 12th from the source sign and counts backward.
    static func rudramsaRaman(sign: Int, offset: Double) -> Int {
        let start = add(sign, 12)
        return addReverse(start, part(offset: offset, divisions: 11))
    }

 /// D-12-style counting: count the occupied part directly from the source
 /// sign. This same shape is reused for D-30 simple and D-150 regular.
    static func dwadasamsa(sign: Int, offset: Double, divisions: Int) -> Int {
        add(sign, part(offset: offset, divisions: divisions))
    }

 /// D-24 Chaturvimsamsa counts from Leo for odd signs and Cancer for even
 /// signs.
    static func chaturvimsamsa(sign: Int, offset: Double, divisions: Int) -> Int {
        let base = sign % 2 == 1 ? leo : cancer
        return add(base, part(offset: offset, divisions: divisions))
    }

 /// Classical D-30 Trimsamsa is unequal: odd signs use Mars/Saturn/Jupiter/
 /// Mercury/Venus spans of 5/5/8/7/5 degrees; even signs use the mirrored
 /// Venus/Mercury/Jupiter/Saturn/Mars sequence.
    static func trimsamsa(sign: Int, offset: Double) -> Int {
 // Boundary checks are inclusive to match the stated degree spans:
 // 0...5, 5...10, 10...18, 18...25, 25...30.
        if sign % 2 == 1 {
            if offset <= 5 { return aries }
            if offset <= 10 { return aquarius }
            if offset <= 18 { return sagittarius }
            if offset <= 25 { return gemini }
            return libra
        } else {
            if offset <= 5 { return taurus }
            if offset <= 12 { return virgo }
            if offset <= 20 { return pisces }
            if offset <= 25 { return capricorn }
            return scorpio
        }
    }

 /// D-40 Khavedamsa counts from Aries for odd signs and Libra for even signs.
    static func khavedamsa(sign: Int, offset: Double) -> Int {
        let base = sign % 2 == 1 ? aries : libra
        return add(base, part(offset: offset, divisions: 40))
    }

 /// D-45 Akshavedamsa starts from Aries, Leo, or Sagittarius according to
 /// source-sign modality.
    static func akshavedamsa(sign: Int, offset: Double, divisions: Int) -> Int {
        let base: Int
 // The source sign's modality picks the fire-sign base. Each occupied
 // part then counts forward from that base.
        switch sign % 3 {
        case 1: base = aries
        case 2: base = leo
        default: base = sagittarius
        }
        return add(base, part(offset: offset, divisions: divisions))
    }

 /// D-60 Shashtyamsa counts the occupied sixtieth directly from the source
 /// sign.
    static func shashtyamsa(sign: Int, offset: Double) -> Int {
        add(sign, part(offset: offset, divisions: 60))
    }

 /// Regular D-150 Nadiamsa counts the occupied one-hundred-fiftieth directly
 /// from the source sign. The CKN variant lives in `NadiamsaCKNTable`.
    static func nadiamsa(sign: Int, offset: Double) -> Int {
        add(sign, part(offset: offset, divisions: 150))
    }
}
