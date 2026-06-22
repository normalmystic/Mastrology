private func invertedElementMap(_ byLord: [GrahaId: [Int]]) -> [Int: GrahaId] {
    var result: [Int: GrahaId] = [:]
    for (lord, numbers) in byLord {
        for number in numbers { result[number] = lord }
    }
    return result
}

/// Element-number → lord maps mirroring JHora's per-element dasa tables.
enum DasaElementMaps {
    static let yoga = invertedElementMap([
        .kethu: [3, 12, 21], .venus: [4, 13, 22], .sun: [5, 14, 23],
        .moon: [6, 15, 24], .mars: [7, 16, 25], .rahu: [8, 17, 26],
        .jupiter: [9, 18, 27], .saturn: [1, 10, 19], .mercury: [2, 11, 20],
    ])

 /// Shared by tithi_ashtottari and tithi_yogini (JHora uses the same tithi map).
    static let tithi = invertedElementMap([
        .sun: [1, 9, 16, 24], .moon: [2, 10, 17, 25], .mars: [3, 11, 18, 26],
        .mercury: [4, 12, 19, 27], .saturn: [7, 15, 22], .jupiter: [5, 13, 20, 28],
        .rahu: [8, 23, 30], .venus: [6, 14, 21, 29],
    ])

    static let karana = invertedElementMap([
        .sun: [2, 9, 16, 23, 30, 37, 44, 51, 58],
        .moon: [3, 10, 17, 24, 31, 38, 45, 52, 59],
        .mars: [4, 11, 18, 25, 32, 39, 46, 53, 60],
        .mercury: [5, 12, 19, 26, 33, 40, 47, 54, 1],
        .jupiter: [6, 13, 20, 27, 34, 41, 48, 55],
        .venus: [7, 14, 21, 28, 35, 42, 49, 56],
        .saturn: [8, 15, 22, 29, 36, 43, 50, 57],
    ])
}
