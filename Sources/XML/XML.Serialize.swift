import W3C_XML

extension XML {
    public struct Serialize: Sendable {
        @usableFromInline
        let xml: XML

        @usableFromInline
        init(xml: XML) {
            self.xml = xml
        }
    }
}

extension XML.Serialize {

    @inlinable
    public func callAsFunction(_ indentation: XML.Serialize.Indentation = .unindented) -> String {
        let bytes = xml.raw.encode(options: indentation.options)
        return String(decoding: bytes, as: UTF8.self)
    }

    @inlinable
    public func bytes(_ indentation: XML.Serialize.Indentation = .unindented) -> [UInt8] {
        xml.raw.encode(options: indentation.options)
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
