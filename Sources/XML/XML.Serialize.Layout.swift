import W3C_XML

extension XML.Serialize {
    public enum Layout: Sendable, Hashable {
        case compacted
        case indented
    }
}

extension XML.Serialize.Layout {
    @usableFromInline
    var options: W3C.XML.Options {
        W3C.XML.Options(prettyPrint: self == .indented)
    }
}
