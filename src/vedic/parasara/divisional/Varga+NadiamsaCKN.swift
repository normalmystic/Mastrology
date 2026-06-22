
/// CKN D-150 sign assignment. The part number comes from the unequal CKN table,
/// then the resulting sign is counted from the source sign just like regular
/// Nadiamsa.
extension Varga {
    static func nadiamsaCKN(sign: Int, offset: Double) -> Int {
        add(sign, NadiamsaCKNTable.part(offset: offset))
    }
}
