public import IETF_RFC_9110

extension IETF.RFC.`6797` {

    @frozen public struct StrictTransportSecurity: Sendable {

        public let maxAge: UInt64

        public let includeSubDomains: Bool

        public init(maxAge: UInt64, includeSubDomains: IncludeSubDomains = .absent) {
            self.maxAge = maxAge
            self.includeSubDomains = includeSubDomains == .present
        }
    }
}

extension IETF.RFC.`6797`.StrictTransportSecurity: Codable, Equatable, Hashable, CustomStringConvertible {
    private init(maxAge: UInt64, includeSubDomains: Bool) {
        self.maxAge = maxAge
        self.includeSubDomains = includeSubDomains
    }

    public var headerValue: String {
        if includeSubDomains {
            return "max-age=\(maxAge); includeSubDomains"
        }
        return "max-age=\(maxAge)"
    }

    public static func parse(_ value: String) -> Self? {
        var maxAge: UInt64?
        var includeSubDomains = false
        var rest = Substring(value)

        while true {
            let end = rest.firstIndex(of: ";") ?? rest.endIndex
            let directive = trimOWS(rest[..<end])

            if !directive.isEmpty {
                let equals = directive.firstIndex(of: "=")
                let name = directive[..<(equals ?? directive.endIndex)]

                if matches(name, "max-age") {
                    guard maxAge == nil, let equals else { return nil }
                    let digits = unquoted(directive[directive.index(after: equals)...])
                    guard !digits.isEmpty,
                        digits.utf8.allSatisfy({ $0 >= 48 && $0 <= 57 }),
                        let parsed = UInt64(digits)
                    else { return nil }
                    maxAge = parsed
                } else if matches(name, "includesubdomains") {
                    guard equals == nil, !includeSubDomains else { return nil }
                    includeSubDomains = true
                }
            }

            guard end < rest.endIndex else { break }
            rest = rest[rest.index(after: end)...]
        }

        guard let maxAge else { return nil }
        return Self(maxAge: maxAge, includeSubDomains: includeSubDomains)
    }

    public init?(_ value: String) {
        guard let parsed = Self.parse(value) else { return nil }
        self = parsed
    }

    public var description: String { headerValue }

    private static func matches(_ name: Substring, _ lowercase: String) -> Bool {
        guard name.utf8.count == lowercase.utf8.count else { return false }
        return zip(name.utf8, lowercase.utf8).allSatisfy { actual, wanted in
            (actual >= 65 && actual <= 90 ? actual + 32 : actual) == wanted
        }
    }

    private static func unquoted(_ value: Substring) -> Substring {
        guard value.count >= 2, value.first == "\"", value.last == "\"" else { return value }
        return value.dropFirst().dropLast()
    }

    private static func trimOWS(_ value: Substring) -> Substring {
        var result = value
        while result.first == " " || result.first == "\t" { result = result.dropFirst() }
        while result.last == " " || result.last == "\t" { result = result.dropLast() }
        return result
    }
}

extension IETF.RFC.`9110`.Field.Name {

    public static var strictTransportSecurity: Self {
        get throws(IETF.RFC.`9110`.Field.Name.Error) {
            try Self("Strict-Transport-Security")
        }
    }
}
