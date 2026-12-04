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
    public func callAsFunction(_ indentation: XML.Serialize.Indentation = .unindented) -> String {
        let bytes = document.raw.encode(options: indentation.options)
        return String(decoding: bytes, as: UTF8.self)
    }

    @inlinable
    public func bytes(_ indentation: XML.Serialize.Indentation = .unindented) -> [UInt8] {
        document.raw.encode(options: indentation.options)
    }

    @available(*, deprecated, message: "rewrite: callAsFunction($0 ? .indented : .unindented)")
    @inlinable
    public func callAsFunction(pretty: Bool) -> String {
        callAsFunction(pretty ? .indented : .unindented)
    }

    @available(*, deprecated, message: "rewrite: bytes($0 ? .indented : .unindented)")
    @inlinable
    public func bytes(pretty: Bool) -> [UInt8] {
        bytes(pretty ? .indented : .unindented)
    }
}
