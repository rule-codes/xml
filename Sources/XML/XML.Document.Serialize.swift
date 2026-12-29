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
    public func callAsFunction(_ layout: XML.Serialize.Layout = .compacted) throws(XML.Error) -> String {
        String(decoding: try bytes(layout), as: UTF8.self)
    }

    @inlinable
    public func bytes(_ layout: XML.Serialize.Layout = .compacted) throws(XML.Error) -> [UInt8] {
        do throws(W3C.XML.Encode.Error) {
            return try document.raw.encode(options: layout.options)
        } catch {
            throw .write(error)
        }
    }
}

extension XML.Document.Serialize: Swift.Equatable {}
extension XML.Document.Serialize: Swift.Hashable {}
