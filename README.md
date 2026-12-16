# xml

Use this package when you read XML by walking its elements by name, build small XML values, or map Swift values to and from XML. Start from `XML` and `XML.Document`. Conform your own types to `XML.Serializable`. For a stream of newline-delimited documents, read with `Stream.Messages` and the decoder `XML.ND.decoder`. If you need the underlying document model itself, use w3c-xml, which this package wraps and re-exports.

## Laws

- Looking up a child by name, by dynamic member or by subscript, returns the first child with that name. A missing name or an out of range index returns a null placeholder instead of trapping. Lookups on a placeholder return placeholders, so a whole path can be chained and checked once with `XML.isNull` or `XML.optional`.
- The placeholder is an element named `_null`. A real element with that name is also treated as null.
- Converting an element to a number or a `Bool` returns nil for a placeholder or empty text. `Bool` accepts true, yes and 1, and false, no and 0, ignoring case.
- `XML.Serializable` encodes a string as `string`, an integer as `integer` and a double as `real`, each with the value as text. A `Bool` is an empty `true` or `false` element, nil is an empty `null` element, and an array is an `array` element with one child per value.
- Decoding reads the text and ignores the element name, except for `Bool`, which reads the name first and falls back to the text, and `Optional`, which decodes nil from a `null` element or a placeholder. Text that isn't a valid number fails with a type mismatch.
- `XML.Serializable.init(xmlString:)` parses a single element. `XML.Serializable.init(xmlBytes:)` parses a whole document and decode its root.
- The package itself throws only syntax errors and type mismatches. Every parse failure is a syntax error at line 0, column 0, with the parser's message, and `XML.Located.Error.offset` is always `.zero`. The other error cases are for your own conformances.
- A string literal that isn't valid XML traps. Interpolated strings are escaped as text, `raw:` strings are inserted as they are, and interpolated `XML` and `XML.Serializable` values are inserted serialized.
- Serializing keeps attributes in the order given, escapes their values, and writes an element with no content as self-closing. `XML.Document.init(root:)` writes no XML declaration. `XML.Document.init(version:encoding:root:)` declares version 1.0 and UTF-8 unless you say otherwise.
- `XML.Text.all` joins the text and CDATA of every descendant in document order. Any other content is skipped.
- `XML.ND.decoder` is a `Stream.Lines` that gives one `Result` for each line. A line ends at LF or CRLF, and a CR just before the end of the stream is dropped too; a CR anywhere else goes to the parser. An empty line gives nothing, and the last document needs no line end. A line that does not parse is a failure, and the stream goes on. A rest that does not parse at the end of the stream throws. Read with `Stream.Messages`, a source that fails is reported as `Failure.below`, never as an end. Each line is copied once into an array for the parser.
