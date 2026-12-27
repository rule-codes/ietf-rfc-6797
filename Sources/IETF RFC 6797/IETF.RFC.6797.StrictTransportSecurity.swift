public import IETF_RFC_9110

extension IETF.RFC.`6797` {

    @frozen public struct StrictTransportSecurity {

        public let maxAge: UInt64

        public let includeSubDomains: Bool

        public init(maxAge: UInt64, includeSubDomains: IncludeSubDomains = .absent) {
            self.maxAge = maxAge
            self.includeSubDomains = includeSubDomains == .present
        }
    }
}

extension IETF.RFC.`6797`.StrictTransportSecurity: Equatable, Hashable {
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
        var rest = value.utf8[...]

        while !rest.isEmpty {
            let directive = trimOWS(rest.prefix { $0 != 0x3B })
            rest = rest.drop { $0 != 0x3B }.dropFirst()
            let name = directive.prefix { $0 != 0x3D }
            let assignment = directive.drop { $0 != 0x3D }

            if matches(name, "max-age") {
                let digits = unquoted(assignment.dropFirst())
                guard maxAge == nil,
                    digits.allSatisfy({ $0 >= 48 && $0 <= 57 }),
                    let parsed = UInt64(Substring(digits))
                else { return nil }
                maxAge = parsed
            } else if matches(name, "includesubdomains") {
                guard assignment.isEmpty, !includeSubDomains else { return nil }
                includeSubDomains = true
            }
        }

        guard let maxAge else { return nil }
        return Self(maxAge: maxAge, includeSubDomains: includeSubDomains)
    }

    private static func matches(_ name: Substring.UTF8View, _ lowercase: String) -> Bool {
        name.elementsEqual(lowercase.utf8) { actual, wanted in
            (actual >= 65 && actual <= 90 ? actual + 32 : actual) == wanted
        }
    }

    private static func unquoted(_ value: Substring.UTF8View) -> Substring.UTF8View {
        guard value.first == 0x22, value.dropFirst().last == 0x22 else { return value }
        return value.dropFirst().dropLast()
    }

    private static func trimOWS(_ value: Substring.UTF8View) -> Substring.UTF8View {
        var result = value.drop { $0 == 0x20 || $0 == 0x09 }
        while result.last == 0x20 || result.last == 0x09 { result = result.dropLast() }
        return result
    }
}
