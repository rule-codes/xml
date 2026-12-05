import W3C_XML

extension XML.Document {
    public struct Serialize: Sendable {
        @usableFromInline
        let document: XML.Document

        @usableFromInline
        init(document: XML.Document) {
            self.document = document
        }
    }
}

extension XML.Document.Serialize {

    @inlinable
    public func callAsFunction(_ layout: XML.Serialize.Layout = .compacted) -> String {
        let bytes = document.raw.encode(options: layout.options)
        return String(decoding: bytes, as: UTF8.self)
    }

    @inlinable
    public func bytes(_ layout: XML.Serialize.Layout = .compacted) -> [UInt8] {
        document.raw.encode(options: layout.options)
    }

    @available(*, deprecated, message: "rewrite: callAsFunction($0 ? .indented : .compacted)")
    @inlinable
    public func callAsFunction(pretty: Bool) -> String {
        callAsFunction(pretty ? .indented : .compacted)
    }

    @available(*, deprecated, message: "rewrite: bytes($0 ? .indented : .compacted)")
    @inlinable
    public func bytes(pretty: Bool) -> [UInt8] {
        bytes(pretty ? .indented : .compacted)
    }
}
