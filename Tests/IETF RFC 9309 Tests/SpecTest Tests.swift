import Testing

@Suite struct `SpecTest Tests` {
    @Test
    func `every case of the specification test is answered as given, but where the package differs on purpose`() throws {
        let cases = try SpecTest.cases()
        var differences: [SpecTest.Difference: Int] = [:]
        for item in cases {
            let difference = SpecTest.Difference(item)
            #expect(item.agrees == (difference == nil), "\(item.id)")
            if let difference { differences[difference, default: 0] += 1 }
        }
        #expect(
            differences == [
                .partialMark: 2, .missingColon: 1, .noName: 2, .indexPage: 1, .encoded: 3, .robotsFile: 4, .nameForm: 3,
            ]
        )
        #expect(try SpecTest.files().count == 41)
        #expect(cases.count == 400)
    }
}
