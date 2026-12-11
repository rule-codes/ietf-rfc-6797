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

        for rawDirective in value.split(separator: ";", omittingEmptySubsequences: false) {
            let directive = trimOWS(rawDirective)
            guard !directive.isEmpty else { continue }

            let parts = directive.split(
                separator: "=",
                maxSplits: 1,
                omittingEmptySubsequences: false
            )
            let name = parts[0].lowercased()

            switch name {
            case "max-age":
                guard maxAge == nil, parts.count == 2 else { return nil }
                let digits = unquoted(parts[1])
                guard !digits.isEmpty,
                    digits.utf8.allSatisfy({ $0 >= 48 && $0 <= 57 }),
                    let parsed = UInt64(digits)
                else { return nil }
                maxAge = parsed

            case "includesubdomains":
                guard parts.count == 1, !includeSubDomains else { return nil }
                includeSubDomains = true

            default:
                continue
            }
        }

        guard let maxAge else { return nil }
        return Self(maxAge: maxAge, includeSubDomains: includeSubDomains)
    }

    public init?(_ value: String) {
        guard let parsed = Self.parse(value) else { return nil }
        self = parsed
    }

    public var description: String { headerValue }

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
