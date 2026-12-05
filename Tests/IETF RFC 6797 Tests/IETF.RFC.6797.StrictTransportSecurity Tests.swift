import IETF_RFC_9110
import Testing

@testable import IETF_RFC_6797

struct `IETF.RFC.6797.StrictTransportSecurity Tests` {}

extension `IETF.RFC.6797.StrictTransportSecurity Tests` {
    @Suite
    struct Unit {
        @Test
        func `field name is owned by RFC 9110`() throws {
            let canonical = try IETF.RFC.`9110`.Field.Name.strictTransportSecurity
            let lowercase = try IETF.RFC.`9110`.Field.Name("strict-transport-security")

            #expect(canonical.rawValue == "Strict-Transport-Security")
            #expect(lowercase == canonical)
        }

        @Test
        func `serializes the required directive`() {
            #expect(
                IETF.RFC.`6797`.StrictTransportSecurity(maxAge: 31_536_000).headerValue
                    == "max-age=31536000"
            )
            #expect(
                IETF.RFC.`6797`.StrictTransportSecurity(
                    maxAge: 31_536_000,
                    includeSubDomains: .present
                ).headerValue == "max-age=31536000; includeSubDomains"
            )
        }
    }

    @Suite
    struct `Edge Case` {
        @Test
        func `rejects a missing or malformed max-age`() {
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("includeSubDomains") == nil)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=-1") == nil)
        }

        @Test
        func `accepts a quoted-string max-age`() {
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=\"31536000\"")?.maxAge == 31_536_000)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=\"0\"; includeSubDomains")?.maxAge == 0)
        }

        @Test
        func `rejects a malformed quoted max-age`() {
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=\"\"") == nil)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=\"") == nil)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=\"60") == nil)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=\"6 0\"") == nil)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=\"\"60\"\"") == nil)
        }

        @Test
        func `ignores unknown directives and skips empty ones`() {
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=60; preload")?.maxAge == 60)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=60; report-uri=\"https://example.com\"")?.maxAge == 60)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=60;")?.maxAge == 60)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=60;; includeSubDomains")?.includeSubDomains == true)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse(";max-age=60")?.maxAge == 60)
        }

        @Test
        func `a repeated directive still invalidates the header`() {
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=60; max-age=70") == nil)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=60; includeSubDomains; includeSubDomains") == nil)
        }
    }

    @Suite
    struct Integration {
        @Test
        func `parses RFC 6797 directives`() {
            let value = IETF.RFC.`6797`.StrictTransportSecurity.parse(
                "  max-age=31536000 ; includeSubDomains  "
            )
            #expect(value?.maxAge == 31_536_000)
            #expect(value?.includeSubDomains == true)
        }
    }
}
