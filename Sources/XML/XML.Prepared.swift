import W3C_XML

extension XML {
    public struct Prepared: Sendable {

        public let depth: Int

        @usableFromInline
        internal init(depth: Int) {
            self.depth = depth
        }
    }
}

extension XML.Prepared {
    @available(*, deprecated, renamed: "depth")
    public var maxDepth: Int { depth }
}

extension XML.Prepared {

    @inlinable
    public func parse(_ string: String) throws(XML.Error) -> XML.Document {
        do throws(W3C.XML.Parse.Error) {
            let doc = try W3C.XML.parse(string, depth: Cardinal(UInt(clamping: depth)))
            return XML.Document(doc)
        } catch {
            throw XML.Error.syntax(message: "\(error)", line: 0, column: 0)
        }
    }

    @inlinable
    public func parse<Bytes>(_ bytes: Bytes) throws(XML.Error) -> XML.Document
    where Bytes: Swift.Collection<UInt8>, Bytes: Sendable {
        do throws(W3C.XML.Parse.Error) {
            let doc = try W3C.XML.parse(bytes, depth: Cardinal(UInt(clamping: depth)))
            return XML.Document(doc)
        } catch {
            throw XML.Error.syntax(message: "\(error)", line: 0, column: 0)
        }
    }

    @inlinable
    public func fragment(_ string: String) throws(XML.Error) -> XML {
        do {
            let element = try W3C.XML.fragment(string)
            return XML(element)
        } catch {
            throw XML.Error.syntax(message: "\(error)", line: 0, column: 0)
        }
    }
}
