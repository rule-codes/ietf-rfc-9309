extension SpecTest {
    static let differences: [Reason: [String]] = [
        .partialMark: [
            "correctness/BOM-characters.textproto#2",
            "correctness/BOM-characters.textproto#3",
        ],
        .missingColon: [
            "correctness/accepted-mistakes.textproto#3"
        ],
        .noName: [
            "correctness/empty-string.textproto#2",
            "correctness/empty-string.textproto#3",
        ],
        .indexPage: [
            "correctness/index-page.textproto#1"
        ],
        .encoded: [
            "correctness/non-ascii-paths.textproto#3",
            "correctness/non-ascii-paths.textproto#5",
            "correctness/non-ascii-paths.textproto#6",
        ],
        .robotsFile: [
            "stress/327748.textproto#6",
            "stress/369883.textproto#6",
            "stress/369883.textproto#10",
            "stress/860237.textproto#10",
        ],
        .nameForm: [
            "correctness/user-agent-name.textproto#2",
            "stress/369883.textproto#7",
            "stress/369883.textproto#8",
        ],
    ]
}
