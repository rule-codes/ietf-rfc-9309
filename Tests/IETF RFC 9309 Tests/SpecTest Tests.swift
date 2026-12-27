import Testing

@Suite struct `SpecTest Tests` {
    static var listed: [String] {
        SpecTest.differences.values.flatMap { $0 }
    }

    @Test
    func `every case of the specification test is answered as given, or is listed as a difference`() throws {
        let cases = try SpecTest.cases()
        var differences: Set<String> = []
        for item in cases where !item.agrees {
            differences.insert(item.id)
        }
        #expect(differences.subtracting(Self.listed) == [])
        #expect(Set(Self.listed).subtracting(differences) == [])
        #expect(try SpecTest.files().count == 41)
        #expect(cases.count == 400)
    }

    @Test
    func `each case is listed once, under a reason`() {
        #expect(Self.listed.count == Set(Self.listed).count)
        #expect(Set(SpecTest.differences.keys) == Set(SpecTest.Reason.allCases))
    }
}
