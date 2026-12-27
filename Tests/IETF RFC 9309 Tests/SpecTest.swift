import Foundation
import IETF_RFC_9309
import Testing

enum SpecTest {
    static let repository = "https://github.com/google/robotstxt-spec-test"
    static let commit = "552ade54b9ce6c121ffc462bceb26941749907a7"
    static let path = "src/main/resources/CTC"
    static let licence = "Apache-2.0, a copy in Fixtures/robotstxt-spec-test LICENSE"
}

extension SpecTest {
    struct Case {
        let id: String
        let robots: [UInt8]
        let url: String
        let agent: String
        let isAllowed: Bool
    }

    static func files() throws -> [String] {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Fixtures/CTC")
        return try ["correctness", "stress"].flatMap { name in
            try FileManager.default.contentsOfDirectory(atPath: folder.appendingPathComponent(name).path)
                .filter { $0.hasSuffix(".textproto") }
                .sorted()
                .map { name + "/" + $0 }
        }
    }

    static func cases() throws -> [Case] {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Fixtures/CTC")
        return try files().flatMap { file in
            var reader = Textproto(Array(try Data(contentsOf: folder.appendingPathComponent(file))))
            var cases: [Case] = []
            for test in reader.message().values(of: "tests") {
                let robots = test.message.values(of: "robotstxt").flatMap(\.bytes)
                for expectation in test.message.values(of: "test_expectations") {
                    let fields = expectation.message
                    cases.append(
                        Case(
                            id: "\(file)#\(cases.count + 1)",
                            robots: robots,
                            url: fields.text(of: "testurl"),
                            agent: fields.text(of: "useragent"),
                            isAllowed: fields.text(of: "expected_outcome") == "ALLOWED"
                        )
                    )
                }
            }
            return cases
        }
    }
}

extension SpecTest.Case {
    var path: Substring {
        let rest = url.range(of: "://").map { url[$0.upperBound...] } ?? url[...]
        let tail = rest.drop { $0 != "/" && $0 != "?" }.prefix { $0 != "#" }
        return tail.isEmpty ? "/" : tail
    }

    var agrees: Bool {
        do {
            let file = IETF.RFC.`9309`.File(parsing: robots)
            let target = try IETF.RFC.`9309`.Path(String(path))
            let crawler = try IETF.RFC.`9309`.User.Agent(agent)
            return file.allows(target, for: crawler) == isAllowed
        } catch {
            return false
        }
    }
}
