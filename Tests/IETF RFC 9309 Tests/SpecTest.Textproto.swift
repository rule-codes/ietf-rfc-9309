extension SpecTest {
    struct Textproto {
        private let input: [UInt8]
        private var index = 0

        init(_ input: [UInt8]) {
            self.input = input
        }
    }
}

extension SpecTest.Textproto {
    indirect enum Value {
        case scalar([UInt8])
        case group([(name: String, value: Value)])
    }
}

extension SpecTest.Textproto.Value {
    var bytes: [UInt8] {
        guard case .scalar(let bytes) = self else { return [] }
        return bytes
    }

    var message: [(name: String, value: SpecTest.Textproto.Value)] {
        guard case .group(let fields) = self else { return [] }
        return fields
    }
}

extension [(name: String, value: SpecTest.Textproto.Value)] {
    func values(of name: String) -> [SpecTest.Textproto.Value] {
        filter { $0.name == name }.map(\.value)
    }

    func text(of name: String) -> String {
        String(decoding: values(of: name).flatMap(\.bytes), as: UTF8.self)
    }
}

extension SpecTest.Textproto {
    mutating func message() -> [(name: String, value: Value)] {
        var fields: [(name: String, value: Value)] = []
        while let byte = next(), byte != UInt8(ascii: "}") {
            if byte == UInt8(ascii: ",") || byte == UInt8(ascii: ";") {
                index += 1
                continue
            }
            let name = String(decoding: word(), as: UTF8.self)
            if next() == UInt8(ascii: ":") { index += 1 }
            if next() == UInt8(ascii: "[") {
                index += 1
                while let byte = next(), byte != UInt8(ascii: "]") {
                    if byte == UInt8(ascii: ",") {
                        index += 1
                    } else {
                        fields.append((name, value()))
                    }
                }
                index += 1
            } else {
                fields.append((name, value()))
            }
        }
        return fields
    }

    private mutating func value() -> Value {
        guard let byte = next() else { return .scalar([]) }
        if byte == UInt8(ascii: "{") {
            index += 1
            let fields = message()
            index += 1
            return .group(fields)
        }
        guard byte == UInt8(ascii: "\"") || byte == UInt8(ascii: "'") else { return .scalar(word()) }
        var bytes: [UInt8] = []
        while let quote = next(), quote == UInt8(ascii: "\"") || quote == UInt8(ascii: "'") {
            index += 1
            string(until: quote, into: &bytes)
        }
        return .scalar(bytes)
    }

    private mutating func next() -> UInt8? {
        while index < input.count {
            if input[index] == UInt8(ascii: "#") {
                while index < input.count, input[index] != UInt8(ascii: "\n") { index += 1 }
            } else if [0x20, 0x09, 0x0A, 0x0D].contains(input[index]) {
                index += 1
            } else {
                return input[index]
            }
        }
        return nil
    }

    private mutating func word() -> [UInt8] {
        let start = index
        while index < input.count, !Array(" \t\r\n:,;{}[]#".utf8).contains(input[index]) { index += 1 }
        return Array(input[start..<index])
    }

    private mutating func string(until quote: UInt8, into bytes: inout [UInt8]) {
        while index < input.count, input[index] != quote {
            guard input[index] == UInt8(ascii: "\\") else {
                bytes.append(input[index])
                index += 1
                continue
            }
            let form = input[index + 1]
            index += 2
            switch form {
            case UInt8(ascii: "n"): bytes.append(0x0A)
            case UInt8(ascii: "r"): bytes.append(0x0D)
            case UInt8(ascii: "t"): bytes.append(0x09)

            case UInt8(ascii: "x"):
                let digits = input[index...].prefix(2).prefix { Character(Unicode.Scalar($0)).isHexDigit }
                bytes.append(UInt8(String(decoding: digits, as: UTF8.self), radix: 16) ?? 0)
                index += digits.count

            default: bytes.append(form)
            }
        }
        index += 1
    }
}
