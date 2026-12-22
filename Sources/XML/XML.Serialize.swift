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
    public func callAsFunction(_ layout: XML.Serialize.Layout = .compacted) -> String {
        let bytes = xml.raw.encode(options: layout.options)
        return String(decoding: bytes, as: UTF8.self)
    }

    @inlinable
    public func bytes(_ layout: XML.Serialize.Layout = .compacted) -> [UInt8] {
        xml.raw.encode(options: layout.options)
    }
}

extension XML.Serialize: Swift.Equatable {}
extension XML.Serialize: Swift.Hashable {}
