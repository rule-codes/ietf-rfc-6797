# ietf-rfc-6797

An independent implementation of IETF RFC 6797. Not affiliated with, endorsed by or certified by the IETF.

Use this package when a server sends an HSTS policy or a client reads one from a Strict-Transport-Security response header.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-6797", branch: "main")`
- `.product(name: "IETF RFC 6797", package: "ietf-rfc-6797")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 6797` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_6797

- `IETF.RFC.6797` (enum)
- `IETF.RFC.6797.StrictTransportSecurity` (struct)
- `IETF.RFC.6797.StrictTransportSecurity.IncludeSubDomains` (enum)
