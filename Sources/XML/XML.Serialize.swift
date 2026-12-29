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
    public func callAsFunction(_ layout: XML.Serialize.Layout = .compacted) throws(XML.Error) -> String {
        String(decoding: try bytes(layout), as: UTF8.self)
    }

    @inlinable
    public func bytes(_ layout: XML.Serialize.Layout = .compacted) throws(XML.Error) -> [UInt8] {
        do throws(W3C.XML.Encode.Error) {
            return try xml.raw.encode(options: layout.options)
        } catch {
            throw .write(error)
        }
    }
}

extension XML.Serialize: Swift.Equatable {}
extension XML.Serialize: Swift.Hashable {}
