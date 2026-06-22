// The shared maha→antara→… recursion used by every `.jhora` dasa.
//
// Each dasa differs only in how it builds its maha periods and how it derives
// a parent period's children. The recursion that walks those down to the
// requested depth is identical, so it lives here once (it previously appeared,
// copy-pasted, in each native dasa).

enum DasaPeriodTree {
    struct Maha<Token> {
        let token: Token
        let startOffset: Double
        let durationYears: Double

        init(token: Token, startOffset: Double, durationYears: Double) {
            self.token = token
            self.startOffset = startOffset
            self.durationYears = durationYears
        }
    }

    struct Leaf<Token> {
        let tokens: [Token]
        let startOffset: Double
        let durationYears: Double
    }

 /// Expands each maha period down to `targetDepth` leaves.
 ///
 /// - Parameters:
 /// - maha: the top-level periods (already including any repeated cycles).
 /// - targetDepth: the leaf depth (1 = maha only, 2 = antara, …).
 /// - children: given a parent's last lord, start offset and duration,
 /// returns the ordered child `(lord, duration)` pairs.
    static func expand<Token>(
        maha: [Maha<Token>],
        targetDepth: Int,
        children: (_ parentLord: Token, _ parentStart: Double, _ parentDuration: Double) -> [(token: Token, durationYears: Double)]
    ) -> [Leaf<Token>] {
        var result: [Leaf<Token>] = []
        for period in maha {
            recurse(
                tokens: [period.token],
                startOffset: period.startOffset,
                durationYears: period.durationYears,
                targetDepth: targetDepth,
                children: children,
                into: &result
            )
        }
        return result
    }

    private static func recurse<Token>(
        tokens: [Token],
        startOffset: Double,
        durationYears: Double,
        targetDepth: Int,
        children: (Token, Double, Double) -> [(token: Token, durationYears: Double)],
        into result: inout [Leaf<Token>]
    ) {
        if tokens.count >= targetDepth {
            result.append(Leaf(tokens: tokens, startOffset: startOffset, durationYears: durationYears))
            return
        }

        guard let parentLord = tokens.last else { return }
        var cursor = startOffset
        for child in children(parentLord, startOffset, durationYears) {
            recurse(
                tokens: tokens + [child.token],
                startOffset: cursor,
                durationYears: child.durationYears,
                targetDepth: targetDepth,
                children: children,
                into: &result
            )
            cursor += child.durationYears
        }
    }
}
