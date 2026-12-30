# xml

Use this package when you read XML by walking its elements by name, build small XML values, or map Swift values to and from XML.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/xml", branch: "main")`
- `.product(name: "XML", package: "xml")`

Module `XML` here has the same name as the one of apple/swift-mmio, and no alias is known to build both into one app.

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `XML` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### XML

- `XML` (struct)
- `XML.Attribute` (struct)
- `XML.Attributes` (struct)
- `XML.Children` (struct)
- `XML.Children.Descendant` (struct)
- `XML.Children.Descendants` (struct)
- `XML.Children.First` (struct)
- `XML.Children.Named` (struct)
- `XML.Coded` (protocol)
- `XML.Coder` (struct)
- `XML.Coder.Body` (typealias)
- `XML.Coder.Buffer` (typealias)
- `XML.Coder.Failure` (typealias)
- `XML.Coder.Input` (typealias)
- `XML.Document` (struct)
- `XML.Document.Serialize` (struct)
- `XML.Element` (struct)
- `XML.Error` (enum)
- `XML.Member` (struct)
- `XML.ND` (enum)
- `XML.Serialize` (struct)
- `XML.Serialize.Layout` (enum)
- `XML.StringInterpolation` (struct)
- `XML.Tag` (struct)
- `XML.Text` (struct)
