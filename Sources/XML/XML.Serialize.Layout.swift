import W3C_XML

extension XML.Serialize {
    /// How serialized XML is laid out: on one line, or one element a line with each child indented below its parent.
    public enum Layout: Sendable, Hashable {
        /// The XML on one line, with no whitespace added.
        case compacted
        /// One element a line, each child indented below its parent.
        case indented
    }
}

extension XML.Serialize.Layout {
    @available(*, deprecated, renamed: "compacted")
    public static var compact: Self { .compacted }
}

extension XML.Serialize.Layout {
    @usableFromInline
    var options: W3C.XML.Options {
        W3C.XML.Options(prettyPrint: self == .indented)
    }
}
