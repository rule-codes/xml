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
}

extension XML.Document.Serialize: Swift.Equatable {}
extension XML.Document.Serialize: Swift.Hashable {}
