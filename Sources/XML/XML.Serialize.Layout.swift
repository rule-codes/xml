import W3C_XML

extension XML.Serialize {
    public enum Layout: Sendable, Hashable {
        case compacted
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
