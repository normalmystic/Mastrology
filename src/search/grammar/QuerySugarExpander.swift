import Foundation

public struct QuerySugarExpander: Sendable {
    public let lexicon: SearchLexicon
    public let sugarLexicon: QuerySugarLexicon

    public init(lexicon: SearchLexicon = .shared, sugarLexicon: QuerySugarLexicon = .default) {
        self.lexicon = lexicon
        self.sugarLexicon = sugarLexicon
    }

    public func expand(_ query: String) throws -> QueryExpansionDraft {
        let original = query
        var working = query.trimmingCharacters(in: .whitespacesAndNewlines)
        var steps: [QueryExpansionStep] = []
        var notes: [String] = []
        var descriptors: [QueryPostFilterDescriptor] = []

        try validateBalanced(working)
        try rejectPlaceholders(working)
        try rejectEmptyLists(working)

        working = try canonicalizePhraseAliases(working, steps: &steps)
        working = try expandControlledNaturalLanguage(working, descriptors: &descriptors, notes: &notes, steps: &steps)

        var canonical = try expandScopedBlocks(working, steps: &steps)
        canonical = try expandLeafSugar(canonical, steps: &steps)

        var displaySteps: [QueryExpansionStep] = []
        var display = try formatScopedBlocksForDisplay(working, steps: &displaySteps)
        display = try expandLeafSugar(display, steps: &displaySteps)

        return QueryExpansionDraft(
            originalQuery: original,
            expandedQuery: display,
            canonicalQuery: canonical,
            postFilterDescriptors: descriptors,
            expansionNotes: notes,
            expansionSteps: steps
        )
    }

    private func expandLeafSugar(_ text: String, steps: inout [QueryExpansionStep]) throws -> String {
        var working = try transformBooleanExpression(text) { leaf in
            try expandMacros(in: leaf, steps: &steps)
        }
        working = try transformBooleanExpression(working) { leaf in
            try lowerNaturalNegation(in: leaf, steps: &steps)
        }
        working = try transformBooleanExpression(working) { leaf in
            try expandQuantifiersAndLists(in: leaf, steps: &steps)
        }
        return working
    }

 // MARK: - Validation

    private func validateBalanced(_ text: String) throws {
        var stack: [(Character, Int)] = []
        let pairs: [Character: Character] = [")": "(", "]": "[", "}": "{"]
        for (offset, ch) in text.enumerated() {
            if ch == "(" || ch == "[" || ch == "{" {
                stack.append((ch, offset))
            } else if let expected = pairs[ch] {
                guard let last = stack.popLast(), last.0 == expected else {
                    throw QuerySugarError(kind: "Malformed syntax", snippet: String(ch), message: "unmatched closing delimiter", column: offset)
                }
            }
        }
        if let last = stack.last {
            throw QuerySugarError(kind: "Malformed syntax", snippet: String(last.0), message: "missing closing delimiter", column: last.1)
        }
    }

    private func rejectPlaceholders(_ text: String) throws {
        if let range = text.range(of: #"<[^>]+>"#, options: .regularExpression) {
            throw QuerySugarError(
                kind: "Placeholder query",
                snippet: String(text[range]),
                message: "placeholder-like tokens are not runnable queries",
                column: text.distance(from: text.startIndex, to: range.lowerBound),
                suggestion: "replace placeholders before parsing"
            )
        }
    }

    private func rejectEmptyLists(_ text: String) throws {
        if let range = text.range(of: #"\[\s*\]"#, options: .regularExpression) {
            throw QuerySugarError(
                kind: "Empty list",
                snippet: String(text[range]),
                message: "lists must contain at least one item",
                column: text.distance(from: text.startIndex, to: range.lowerBound)
            )
        }
    }

 // MARK: - Phrase aliases

    private func canonicalizePhraseAliases(_ text: String, steps: inout [QueryExpansionStep]) throws -> String {
        var result = text
        for phrase in sugarLexicon.supportedPhraseAliases.sorted(by: { $0.count > $1.count }) {
            guard let replacement = sugarLexicon.phraseAlias(phrase) else { continue }
            let before = result
            result = replacePhrase(phrase, with: replacement, in: result)
            if result != before {
                try rejectSugarDomainCollision(phrase, sugarKind: "phrase alias")
                steps.append(QueryExpansionStep(kind: "alias", input: phrase, output: replacement))
            }
        }
        return result
    }

    private func replacePhrase(_ phrase: String, with replacement: String, in text: String) -> String {
        let pattern = #"(?i)(?<![A-Za-z0-9])"# + NSRegularExpression.escapedPattern(for: phrase) + #"(?![A-Za-z0-9])"#
        guard let re = try? NSRegularExpression(pattern: pattern) else { return text }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return re.stringByReplacingMatches(in: text, range: range, withTemplate: replacement)
    }

 // MARK: - Controlled natural language

    private func expandControlledNaturalLanguage(
        _ text: String,
        descriptors: inout [QueryPostFilterDescriptor],
        notes: inout [String],
        steps: inout [QueryExpansionStep]
    ) throws -> String {
        try transformBooleanExpression(text) { leaf in
            let trimmed = leaf.trimmed
            let lower = trimmed.lowercased()

            if lower.contains(" unless ") {
                return try expandUnlessTemplate(trimmed, descriptors: &descriptors, notes: &notes, steps: &steps)
            }

            if lower == "the yoga is strongest during the dasha of either lord"
                || lower == "effects are strongest during the dasha of either lord" {
                guard let subjects = nearestExplicitList(before: text, phrase: trimmed) else {
                    throw QuerySugarError(
                        kind: "Ambiguous CNL phrase",
                        snippet: trimmed,
                        message: "dasha phrase needs a resolvable subject list",
                        suggestion: "place an explicit list earlier, e.g. all([9th lord, 10th lord] dignified)"
                    )
                }
                descriptors.append(.dashaIntersection(subjects: subjects))
                notes.append("Dasha timing is descriptor-only and not automatically applied.")
                let output = tautology(subjects: subjects)
                steps.append(QueryExpansionStep(kind: "cnl-dasha", input: trimmed, output: output))
                return output
            }

            if lower == "neither planet is afflicted" || lower == "neither planets are afflicted" {
                guard let subjects = nearestExplicitList(before: text, phrase: trimmed) else {
                    throw QuerySugarError(
                        kind: "Ambiguous CNL phrase",
                        snippet: "neither planet",
                        message: "\"neither planet\" needs an explicit target list",
                        column: 0,
                        suggestion: "neither [9th lord, 10th lord] is afflicted"
                    )
                }
                let output = "none([mars, saturn, rahu, ketu] afflicts [\(subjects.joined(separator: ", "))])"
                steps.append(QueryExpansionStep(kind: "cnl", input: trimmed, output: output))
                return output
            }

            if let subjects = parseNeitherListAfflicted(trimmed) {
                let output = "none([mars, saturn, rahu, ketu] afflicts [\(subjects.joined(separator: ", "))])"
                steps.append(QueryExpansionStep(kind: "cnl", input: trimmed, output: output))
                return output
            }

            if let subjects = parseBothListDignified(trimmed) {
                let output = "all([\(subjects.joined(separator: ", "))] dignified)"
                steps.append(QueryExpansionStep(kind: "cnl", input: trimmed, output: output))
                return output
            }

            if lower == "both planets are dignified" || lower == "both lords are dignified" {
                guard let subjects = nearestExplicitList(before: text, phrase: trimmed) else {
                    throw QuerySugarError(kind: "Ambiguous CNL phrase", snippet: trimmed, message: "phrase needs an explicit subject list")
                }
                let output = "all([\(subjects.joined(separator: ", "))] dignified)"
                steps.append(QueryExpansionStep(kind: "cnl", input: trimmed, output: output))
                return output
            }

            if lower == "both lords are in kendra or trikona" || lower == "both planets are in kendra or trikona" {
                guard let subjects = nearestExplicitList(before: text, phrase: trimmed) else {
                    throw QuerySugarError(kind: "Ambiguous CNL phrase", snippet: trimmed, message: "phrase needs an explicit subject list")
                }
                let output = "all([\(subjects.joined(separator: ", "))] in kendraOrTrikona)"
                steps.append(QueryExpansionStep(kind: "cnl", input: trimmed, output: output))
                return output
            }

            if lower.hasPrefix("neither ") || lower.hasPrefix("both ") || lower.contains(" during the dasha of ") {
                throw QuerySugarError(
                    kind: "Unsupported natural-language template",
                    snippet: trimmed,
                    message: "this controlled natural-language phrase is not supported",
                    suggestion: "use explicit DSL or one of the documented CNL templates"
                )
            }

            return leaf
        }
    }

    private func expandUnlessTemplate(
        _ leaf: String,
        descriptors: inout [QueryPostFilterDescriptor],
        notes: inout [String],
        steps: inout [QueryExpansionStep]
    ) throws -> String {
        let parts = leaf.splitOnce(keyword: "unless")
        guard let base = parts?.left.trimmed, let exception = parts?.right.trimmed else {
            throw QuerySugarError(kind: "Malformed unless", snippet: leaf, message: "expected '<base> unless <exception>'")
        }
        let targets: [String]
        if let explicit = parseNeitherListAfflicted(base) {
            targets = explicit
        } else if base.lowercased() == "neither planet is afflicted" {
            throw QuerySugarError(
                kind: "Ambiguous CNL phrase",
                snippet: "neither planet",
                message: "\"neither planet\" needs an explicit target list",
                suggestion: "neither [9th lord, 10th lord] is afflicted"
            )
        } else {
            throw QuerySugarError(kind: "Unsupported unless base", snippet: base, message: "only 'neither [targets] is afflicted unless ...' is supported")
        }

        let lowerException = exception.lowercased()
        let exceptionKind: MaleficAfflictionException
        switch lowerException {
        case "the malefic owns a friendly house", "the malefic owns friendly house":
            exceptionKind = .ownsFriendlyHouse
        case "the malefic owns an exalted house", "the malefic owns a exalted house", "the malefic owns exalted house":
            exceptionKind = .ownsExaltedHouse
        case "the malefic is a functional benefic", "the malefic is functional benefic":
            exceptionKind = .functionalBenefic
        case "the malefic is exalted":
            descriptors.append(.manualJudgement(label: "Malefic exaltation exception", details: "Evaluate pairwise for the afflicting malefic."))
            notes.append("Malefic exaltation exception is descriptor-only unless lowered pairwise by a caller.")
            let output = afflictionTautology(targets: targets)
            steps.append(QueryExpansionStep(kind: "cnl-unless", input: leaf, output: output))
            return output
        default:
            throw QuerySugarError(
                kind: "Unsupported unless clause",
                snippet: exception,
                message: "unknown exception template",
                suggestion: "unless the malefic owns a friendly house"
            )
        }

        let afflictors = ["mars", "saturn", "rahu", "ketu"]
        descriptors.append(.maleficAfflictionException(afflictors: afflictors, targets: targets, exception: exceptionKind))
        notes.append("Conditional malefic-affliction exception is descriptor-only and not automatically applied.")
        let output = afflictionTautology(targets: targets)
        steps.append(QueryExpansionStep(kind: "cnl-unless", input: leaf, output: output))
        return output
    }

    private func parseNeitherListAfflicted(_ text: String) -> [String]? {
        let lower = text.lowercased()
        guard lower.hasPrefix("neither "), lower.hasSuffix(" is afflicted") || lower.hasSuffix(" are afflicted") else { return nil }
        let start = text.index(text.startIndex, offsetBy: "neither ".count)
        let suffix = lower.hasSuffix(" is afflicted") ? " is afflicted" : " are afflicted"
        let end = text.index(text.endIndex, offsetBy: -suffix.count)
        let listText = String(text[start..<end]).trimmed
        guard listText.hasPrefix("["), listText.hasSuffix("]") else { return nil }
        return splitList(String(listText.dropFirst().dropLast()))
    }

    private func parseBothListDignified(_ text: String) -> [String]? {
        let lower = text.lowercased()
        guard lower.hasPrefix("both "), lower.hasSuffix(" are dignified") else { return nil }
        let start = text.index(text.startIndex, offsetBy: "both ".count)
        let end = text.index(text.endIndex, offsetBy: -" are dignified".count)
        let listText = String(text[start..<end]).trimmed
        guard listText.hasPrefix("["), listText.hasSuffix("]") else { return nil }
        return splitList(String(listText.dropFirst().dropLast()))
    }

    private func nearestExplicitList(before text: String, phrase: String) -> [String]? {
        let searchText: String
        if let range = text.range(of: phrase) {
            searchText = String(text[..<range.lowerBound])
        } else {
            searchText = text
        }
        var result: [String]?
        var i = searchText.startIndex
        while i < searchText.endIndex {
            if searchText[i] == "[", let end = matchingDelimiter(in: searchText, openAt: i, open: "[", close: "]") {
                result = splitList(String(searchText[searchText.index(after: i)..<end]))
                i = searchText.index(after: end)
            } else {
                i = searchText.index(after: i)
            }
        }
        return result
    }

 // MARK: - Scoped blocks

    private func expandScopedBlocks(_ text: String, steps: inout [QueryExpansionStep]) throws -> String {
        var result = ""
        var i = text.startIndex
        while i < text.endIndex {
            if startsWithWord("in", in: text, at: i) {
                var cursor = text.index(i, offsetBy: 2)
                skipWhitespace(in: text, index: &cursor)
                let divisionStart = cursor
                let division = readWord(in: text, index: &cursor)
                var afterDivision = cursor
                skipWhitespace(in: text, index: &afterDivision)
                if !division.isEmpty, lexicon.division(division) != nil, afterDivision < text.endIndex, text[afterDivision] == "{" {
                    guard let close = matchingDelimiter(in: text, openAt: afterDivision, open: "{", close: "}") else {
                        throw QuerySugarError(kind: "Malformed scoped block", snippet: String(text[i...]), message: "missing '}'")
                    }
                    let inner = String(text[text.index(after: afterDivision)..<close])
                    let expandedInner = try expandScopedInner(inner, division: division, steps: &steps)
                    let input = String(text[i...close])
                    steps.append(QueryExpansionStep(kind: "scope", input: input, output: expandedInner))
                    result += expandedInner
                    i = text.index(after: close)
                    continue
                } else {
                    result.append(text[i])
                    i = text.index(after: i)
                    _ = divisionStart
                    continue
                }
            }
            result.append(text[i])
            i = text.index(after: i)
        }
        return result
    }

    private func formatScopedBlocksForDisplay(_ text: String, steps: inout [QueryExpansionStep]) throws -> String {
        var result = ""
        var i = text.startIndex
        while i < text.endIndex {
            if startsWithWord("in", in: text, at: i) {
                var cursor = text.index(i, offsetBy: 2)
                skipWhitespace(in: text, index: &cursor)
                let division = readWord(in: text, index: &cursor)
                var afterDivision = cursor
                skipWhitespace(in: text, index: &afterDivision)
                if !division.isEmpty, lexicon.division(division) != nil, afterDivision < text.endIndex, text[afterDivision] == "{" {
                    guard let close = matchingDelimiter(in: text, openAt: afterDivision, open: "{", close: "}") else {
                        throw QuerySugarError(kind: "Malformed scoped block", snippet: String(text[i...]), message: "missing '}'")
                    }
                    let inner = String(text[text.index(after: afterDivision)..<close])
                    let expandedInner = try expandLeafSugar(inner, steps: &steps)
                    result += "in \(division) { \(expandedInner) }"
                    i = text.index(after: close)
                    continue
                }
            }
            result.append(text[i])
            i = text.index(after: i)
        }
        return result
    }

    private func expandScopedInner(_ inner: String, division: String, steps: inout [QueryExpansionStep]) throws -> String {
        let expanded = transformBooleanExpression(inner) { leaf in
            "in \(division) \(leaf.trimmed)"
        }
        return "(\(expanded))"
    }

 // MARK: - Leaf transforms

    private func expandMacros(in leaf: String, steps: inout [QueryExpansionStep]) throws -> String {
        let trimmed = leaf.trimmed
        let lower = trimmed.lowercased()
        if let parts = trimmed.splitOnce(phrase: " mutual aspects ") {
            let output = "(\(parts.left.trimmed) aspects \(parts.right.trimmed) and \(parts.right.trimmed) aspects \(parts.left.trimmed))"
            steps.append(QueryExpansionStep(kind: "macro", input: trimmed, output: output))
            return output
        }
        if let parts = trimmed.splitOnce(phrase: " exchanges ") {
            let output = "(\(parts.right.trimmed) is signlordof \(parts.left.trimmed) and \(parts.left.trimmed) is signlordof \(parts.right.trimmed))"
            steps.append(QueryExpansionStep(kind: "macro", input: trimmed, output: output))
            return output
        }
        if lower.hasSuffix(" dignified") {
            let subject = String(trimmed.dropLast(" dignified".count)).trimmed
            guard !subject.isEmpty else {
                throw QuerySugarError(kind: "Unsupported macro", snippet: trimmed, message: "'dignified' needs a subject")
            }
            let output = "(\(subject) is exalted or \(subject) in own or \(subject) in moolatrikona or \(subject) in friendly)"
            steps.append(QueryExpansionStep(kind: "macro", input: trimmed, output: output))
            return output
        }
        return leaf
    }

    private func lowerNaturalNegation(in leaf: String, steps: inout [QueryExpansionStep]) throws -> String {
        let trimmed = leaf.trimmed
        let lower = trimmed.lowercased()
        if lower.hasPrefix("not ") || lower.hasPrefix("all(") || lower.hasPrefix("any(") || lower.hasPrefix("none(") { return leaf }
        if let parts = trimmed.splitOnce(phrase: " is not in ") {
            if parts.left.trimmed.hasPrefix("[") { return leaf }
            let output = "not \(parts.left.trimmed) in \(parts.right.trimmed)"
            steps.append(QueryExpansionStep(kind: "negation", input: trimmed, output: output))
            return output
        }
        if let parts = trimmed.splitOnce(phrase: " is not ") {
            if parts.left.trimmed.hasPrefix("[") { return leaf }
            let output = "not \(parts.left.trimmed) is \(parts.right.trimmed)"
            steps.append(QueryExpansionStep(kind: "negation", input: trimmed, output: output))
            return output
        }
        return leaf
    }

    private func expandQuantifiersAndLists(in leaf: String, steps: inout [QueryExpansionStep]) throws -> String {
        let trimmed = leaf.trimmed
        if let expanded = try expandImplicitSubjectListQuantifier(trimmed, steps: &steps) {
            return expanded
        }
        if let expanded = try expandSubjectListQuantifier(trimmed, steps: &steps) {
            return expanded
        }
        return try expandTargetListAndSet(in: trimmed, steps: &steps)
    }

    private func expandImplicitSubjectListQuantifier(_ leaf: String, steps: inout [QueryExpansionStep]) throws -> String? {
        guard leaf.hasPrefix("[") else { return nil }
        guard let close = matchingDelimiter(in: leaf, openAt: leaf.startIndex, open: "[", close: "]") else {
            throw QuerySugarError(kind: "Malformed list", snippet: leaf, message: "missing ']'")
        }
        let subjects = splitList(String(leaf[leaf.index(after: leaf.startIndex)..<close]))
        guard !subjects.isEmpty else {
            throw QuerySugarError(kind: "Empty list", snippet: leaf, message: "subject list cannot be empty")
        }
        var rest = String(leaf[leaf.index(after: close)...]).trimmed
        guard !rest.isEmpty else {
            throw QuerySugarError(kind: "Missing predicate", snippet: leaf, message: "subject list needs a predicate")
        }

        let mode: String
        let lowerRest = rest.lowercased()
        if lowerRest == "not" {
            throw QuerySugarError(kind: "Missing predicate", snippet: leaf, message: "not needs a predicate after the subject list")
        }
        if lowerRest.hasPrefix("not ") {
            mode = "none"
            rest = String(rest.dropFirst("not ".count)).trimmed
            guard !rest.isEmpty else {
                throw QuerySugarError(kind: "Missing predicate", snippet: leaf, message: "not needs a predicate after the subject list")
            }
        } else {
            mode = "all"
        }

        let normalized = "\(mode)([\(subjects.joined(separator: ", "))] \(rest))"
        guard let expanded = try expandSubjectListQuantifier(normalized, steps: &steps) else {
            throw QuerySugarError(kind: "Malformed list", snippet: leaf, message: "could not expand implicit subject-list quantifier")
        }
        steps.append(QueryExpansionStep(kind: "implicit-quantifier", input: leaf, output: normalized))
        return expanded
    }

    private func expandSubjectListQuantifier(_ leaf: String, steps: inout [QueryExpansionStep]) throws -> String? {
        let lower = leaf.lowercased()
        let modes = ["all", "any", "none"]
        guard let mode = modes.first(where: { lower.hasPrefix("\($0)(") }), leaf.hasSuffix(")") else { return nil }
        let start = leaf.index(leaf.startIndex, offsetBy: mode.count + 1)
        let inner = String(leaf[start..<leaf.index(before: leaf.endIndex)]).trimmed
        guard inner.hasPrefix("[") else { return nil }
        guard let close = matchingDelimiter(in: inner, openAt: inner.startIndex, open: "[", close: "]") else {
            throw QuerySugarError(kind: "Malformed list", snippet: leaf, message: "missing ']'")
        }
        let subjects = splitList(String(inner[inner.index(after: inner.startIndex)..<close]))
        guard !subjects.isEmpty else {
            throw QuerySugarError(kind: "Empty list", snippet: leaf, message: "subject list cannot be empty")
        }
        let rest = String(inner[inner.index(after: close)...]).trimmed
        guard !rest.isEmpty else {
            throw QuerySugarError(kind: "Missing predicate", snippet: leaf, message: "\(mode)(...) needs a predicate after the subject list")
        }

        let expandedSubjects = try subjects.map { subject in
            try transformBooleanExpression("\(subject) \(rest)") { innerLeaf in
                let macroExpanded = try expandMacros(in: innerLeaf, steps: &steps)
                let negationExpanded = try lowerNaturalNegation(in: macroExpanded, steps: &steps)
                return try expandTargetListAndSet(in: negationExpanded, steps: &steps)
            }
        }
        let anyExpanded = expandedSubjects.joined(separator: " or ")
        let output: String
        switch mode {
        case "all":
            output = "(\(expandedSubjects.joined(separator: " and ")))"
        case "any":
            output = "(\(anyExpanded))"
        default:
            output = "not (\(anyExpanded))"
        }
        steps.append(QueryExpansionStep(kind: "quantifier", input: leaf, output: output))
        return output
    }

    private func expandTargetListAndSet(in leaf: String, steps: inout [QueryExpansionStep]) throws -> String {
        let normalized = replacePhrase("kendra or trikona", with: "kendraOrTrikona", in: leaf)
        let setExpanded = try expandSingleNamedSet(in: normalized, steps: &steps)
        guard let open = firstTopLevelListOpen(in: setExpanded) else { return setExpanded }
        guard let close = matchingDelimiter(in: setExpanded, openAt: open, open: "[", close: "]") else {
            throw QuerySugarError(kind: "Malformed list", snippet: setExpanded, message: "missing ']'")
        }
        let prefix = String(setExpanded[..<open])
        let listContents = String(setExpanded[setExpanded.index(after: open)..<close])
        let suffix = String(setExpanded[setExpanded.index(after: close)...]).trimmed
        if !suffix.isEmpty {
            throw QuerySugarError(kind: "Unsupported list target", snippet: setExpanded, message: "tokens after a target list are not supported")
        }
        let items = try flattenSetItems(splitList(listContents))
        guard !items.isEmpty else {
            throw QuerySugarError(kind: "Empty list", snippet: setExpanded, message: "target list cannot be empty")
        }
        let output: String
        let trimmedPrefix = prefix.trimmed
        if trimmedPrefix.lowercased().hasPrefix("not ") {
            let positivePrefix = String(trimmedPrefix.dropFirst("not ".count))
            output = "not (\(items.map { "\(positivePrefix) \($0)" }.joined(separator: " or ")))"
        } else {
            output = "(\(items.map { "\(prefix)\($0)" }.joined(separator: " or ")))"
        }
        steps.append(QueryExpansionStep(kind: "list", input: leaf, output: output))
        return output
    }

    private func expandSingleNamedSet(in leaf: String, steps: inout [QueryExpansionStep]) throws -> String {
        let words = leaf.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        guard words.count >= 3 else { return leaf }
        for idx in 1..<(words.count - 1) where words[idx].lowercased() == "in" {
            let target = words[idx + 1]
            if let houses = sugarLexicon.houseSet(target) {
                try rejectSugarDomainCollision(target, sugarKind: "house set")
                let output = (Array(words[..<(idx + 1)]) + ["[\(houses.map(String.init).joined(separator: ", "))]"] + Array(words.dropFirst(idx + 2))).joined(separator: " ")
                steps.append(QueryExpansionStep(kind: "set", input: leaf, output: output))
                return output
            }
            if target.lowercased().hasSuffix("set") {
                throw QuerySugarError(
                    kind: "Unknown named set",
                    snippet: target,
                    message: "unknown named set",
                    suggestion: sugarLexicon.supportedHouseSets.joined(separator: ", ")
                )
            }
        }
        return leaf
    }

    private func flattenSetItems(_ items: [String]) throws -> [String] {
        var flattened: [String] = []
        for item in items {
            if let houses = sugarLexicon.houseSet(item) {
                try rejectSugarDomainCollision(item, sugarKind: "house set")
                flattened.append(contentsOf: houses.map(String.init))
            } else {
                flattened.append(item)
            }
        }
        return flattened
    }

    private func rejectSugarDomainCollision(_ token: String, sugarKind: String) throws {
        guard let meaning = domainMeaning(of: token) else { return }
        throw QuerySugarError(
            kind: "Sugar/domain alias collision",
            snippet: token,
            message: "\(sugarKind) '\(token)' also resolves as \(meaning) in SearchLexicon",
            suggestion: "rename the custom alias or use an explicit list"
        )
    }

    private func domainMeaning(of token: String) -> String? {
        if lexicon.body(token) != nil { return "a body" }
        if lexicon.sign(token) != nil { return "a sign" }
        if lexicon.star27(token) != nil { return "a 27-nakshatra" }
        if lexicon.star28(token) != nil { return "a 28-nakshatra" }
        if lexicon.house(token) != nil { return "a house" }
        if lexicon.division(token) != nil { return "a division" }
        if lexicon.weekday(token) != nil { return "a weekday" }
        return nil
    }

 // MARK: - Expression helpers

    private func transformBooleanExpression(_ text: String, transform: (String) throws -> String) rethrows -> String {
        let trimmed = text.trimmed
        if let parts = splitTopLevel(trimmed, keyword: "or") {
            return try parts.map { try transformBooleanExpression($0, transform: transform) }.joined(separator: " or ")
        }
        if let parts = splitTopLevel(trimmed, keyword: "and") {
            return try parts.map { try transformBooleanExpression($0, transform: transform) }.joined(separator: " and ")
        }
        if isFullyWrapped(trimmed) {
            let inner = String(trimmed[trimmed.index(after: trimmed.startIndex)..<trimmed.index(before: trimmed.endIndex)])
            return try "(\(transformBooleanExpression(inner, transform: transform)))"
        }
        return try transform(trimmed)
    }

    private func splitTopLevel(_ text: String, keyword: String) -> [String]? {
        var parts: [String] = []
        var start = text.startIndex
        var i = text.startIndex
        var depthParen = 0
        var depthBracket = 0
        var depthBrace = 0
        while i < text.endIndex {
            let ch = text[i]
            switch ch {
            case "(": depthParen += 1
            case ")": depthParen -= 1
            case "[": depthBracket += 1
            case "]": depthBracket -= 1
            case "{": depthBrace += 1
            case "}": depthBrace -= 1
            default: break
            }
            if depthParen == 0, depthBracket == 0, depthBrace == 0, startsWithWord(keyword, in: text, at: i) {
                parts.append(String(text[start..<i]).trimmed)
                i = text.index(i, offsetBy: keyword.count)
                start = i
                continue
            }
            i = text.index(after: i)
        }
        guard !parts.isEmpty else { return nil }
        parts.append(String(text[start...]).trimmed)
        return parts
    }

    private func isFullyWrapped(_ text: String) -> Bool {
        guard text.first == "(", let close = matchingDelimiter(in: text, openAt: text.startIndex, open: "(", close: ")") else {
            return false
        }
        return close == text.index(before: text.endIndex)
    }

    private func firstTopLevelListOpen(in text: String) -> String.Index? {
        var depthParen = 0
        var depthBrace = 0
        var i = text.startIndex
        while i < text.endIndex {
            switch text[i] {
            case "(": depthParen += 1
            case ")": depthParen -= 1
            case "{": depthBrace += 1
            case "}": depthBrace -= 1
            case "[" where depthParen == 0 && depthBrace == 0:
                return i
            default:
                break
            }
            i = text.index(after: i)
        }
        return nil
    }

    private func matchingDelimiter(in text: String, openAt: String.Index, open: Character, close: Character) -> String.Index? {
        var depth = 0
        var i = openAt
        while i < text.endIndex {
            if text[i] == open { depth += 1 }
            if text[i] == close {
                depth -= 1
                if depth == 0 { return i }
            }
            i = text.index(after: i)
        }
        return nil
    }

    private func splitList(_ text: String) -> [String] {
        var items: [String] = []
        var start = text.startIndex
        var i = text.startIndex
        var depthParen = 0
        var depthBracket = 0
        while i < text.endIndex {
            switch text[i] {
            case "(": depthParen += 1
            case ")": depthParen -= 1
            case "[": depthBracket += 1
            case "]": depthBracket -= 1
            case "," where depthParen == 0 && depthBracket == 0:
                items.append(String(text[start..<i]).trimmed)
                start = text.index(after: i)
            default:
                break
            }
            i = text.index(after: i)
        }
        items.append(String(text[start...]).trimmed)
        return items.filter { !$0.isEmpty }
    }

    private func startsWithWord(_ word: String, in text: String, at index: String.Index) -> Bool {
        guard index <= text.endIndex else { return false }
        let end = text.index(index, offsetBy: word.count, limitedBy: text.endIndex) ?? text.endIndex
        guard String(text[index..<end]).lowercased() == word.lowercased() else { return false }
        if index > text.startIndex {
            let before = text[text.index(before: index)]
            if before.isLetter || before.isNumber { return false }
        }
        if end < text.endIndex {
            let after = text[end]
            if after.isLetter || after.isNumber { return false }
        }
        return true
    }

    private func skipWhitespace(in text: String, index: inout String.Index) {
        while index < text.endIndex, text[index].isWhitespace {
            index = text.index(after: index)
        }
    }

    private func readWord(in text: String, index: inout String.Index) -> String {
        let start = index
        while index < text.endIndex {
            let ch = text[index]
            if ch.isWhitespace || ch == "{" || ch == "}" || ch == "(" || ch == ")" || ch == "[" || ch == "]" || ch == "," {
                break
            }
            index = text.index(after: index)
        }
        return String(text[start..<index])
    }

    private func afflictionTautology(targets: [String]) -> String {
        let afflictors = ["mars", "saturn", "rahu", "ketu"]
        var clauses: [String] = []
        for afflictor in afflictors {
            clauses.append(contentsOf: targets.map { target in
                "(\(afflictor) afflicts \(target) or not \(afflictor) afflicts \(target))"
            })
        }
        return "(\(clauses.joined(separator: " and ")))"
    }

    private func tautology(subjects: [String]) -> String {
        let subject = subjects.first ?? "moon"
        return "(\(subject) longitude >= 0 or not \(subject) longitude >= 0)"
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }

    func splitOnce(phrase: String) -> (left: String, right: String)? {
        guard let range = range(of: phrase, options: [.caseInsensitive]) else { return nil }
        return (String(self[..<range.lowerBound]), String(self[range.upperBound...]))
    }

    func splitOnce(keyword: String) -> (left: String, right: String)? {
        let pattern = #"(?i)\b"# + NSRegularExpression.escapedPattern(for: keyword) + #"\b"#
        guard let re = try? NSRegularExpression(pattern: pattern) else { return nil }
        let range = NSRange(startIndex..<endIndex, in: self)
        guard let match = re.firstMatch(in: self, range: range),
              let swiftRange = Range(match.range, in: self) else { return nil }
        return (String(self[..<swiftRange.lowerBound]), String(self[swiftRange.upperBound...]))
    }
}
