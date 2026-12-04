import W3C_XML

extension XML.Serialize {
    /// Whether serialized XML is laid out on lines, one element a line and each child indented below its parent.
    public enum Indentation: Sendable, Hashable {
        /// The XML on one line, with no whitespace added.
        case unindented
        /// One element a line, each child indented below its parent.
        case indented
    }
}

extension XML.Serialize.Indentation {
    @usableFromInline
    var options: W3C.XML.Options {
        W3C.XML.Options(prettyPrint: self == .indented)
    }
}
