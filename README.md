# ietf-rfc-9309

An independent implementation of IETF RFC 9309. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you publish or read a /robots.txt file, the Robots Exclusion Protocol of RFC 9309.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-9309", branch: "main")`
- `.product(name: "IETF RFC 9309", package: "ietf-rfc-9309")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 9309` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_9309

- `IETF.RFC.9309` (enum)
- `IETF.RFC.9309.File` (struct)
- `IETF.RFC.9309.Group` (struct)
- `IETF.RFC.9309.Group.Error` (enum)
- `IETF.RFC.9309.Path` (struct)
- `IETF.RFC.9309.Path.Error` (enum)
- `IETF.RFC.9309.Pattern` (struct)
- `IETF.RFC.9309.Pattern.Error` (enum)
- `IETF.RFC.9309.Record` (struct)
- `IETF.RFC.9309.Record.Error` (enum)
- `IETF.RFC.9309.Rule` (struct)
- `IETF.RFC.9309.Rule.Kind` (enum)
- `IETF.RFC.9309.User` (enum)
- `IETF.RFC.9309.User.Agent` (struct)
- `IETF.RFC.9309.User.Agent.Error` (enum)
