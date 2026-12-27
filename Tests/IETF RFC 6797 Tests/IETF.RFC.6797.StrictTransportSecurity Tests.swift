import IETF_RFC_9110
import Testing

@testable import IETF_RFC_6797

struct `IETF.RFC.6797.StrictTransportSecurity Tests` {}

extension `IETF.RFC.6797.StrictTransportSecurity Tests` {
    @Suite
    struct Unit {
        @Test
        func `field name is owned by RFC 9110`() throws {
            let canonical = IETF.RFC.`9110`.Field.Name.strictTransportSecurity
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

        @Test(arguments: ["", ";", "max-age", "max-age=", "max-age=+60", "max-age=6x", "max-age=18446744073709551616"])
        func `a value without a whole number of seconds gives no policy`(value: String) {
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse(value) == nil)
        }

        @Test
        func `max-age takes every digit up to the largest number`() {
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=1234567890")?.maxAge == 1_234_567_890)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=18446744073709551615")?.maxAge == .max)
        }

        @Test
        func `directive names are read without case`() {
            let value = IETF.RFC.`6797`.StrictTransportSecurity.parse("MAX-AGE=60; INCLUDESUBDOMAINS")
            #expect(value == IETF.RFC.`6797`.StrictTransportSecurity(maxAge: 60, includeSubDomains: .present))
        }

        @Test
        func `a longer or shorter name is another directive`() {
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-ag=60") == nil)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-ages=60") == nil)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=60; includeSubDomain")?.includeSubDomains == false)
        }

        @Test
        func `a Greek question mark, equal to a semicolon as a character, separates nothing`() {
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=60\u{37E} includeSubDomains") == nil)
        }

        @Test
        func `includeSubDomains takes no value`() {
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=60; includeSubDomains=1") == nil)
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("max-age=60; includeSubDomains=") == nil)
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
            #expect(IETF.RFC.`6797`.StrictTransportSecurity.parse("\tmax-age=31536000\t;\tincludeSubDomains\t") == value)
        }
    }
}
