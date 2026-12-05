internal import Array
internal import Buffer_Linear
internal import Buffer_Sharing
public import Cardinal
import W3C_XML

extension XML {

    public struct Parse: Sendable {
        @usableFromInline
        internal init() {}

        @usableFromInline
        internal let depth: Int = 10000
    }

    public static var parse: Parse { Parse() }
}

extension XML.Parse {

    @inlinable
    public func callAsFunction(_ string: String) throws(XML.Error) -> XML.Document {
        do throws(W3C.XML.Parse.Error) {
            let doc = try W3C.XML.parse(string, maxDepth: depth)
            return XML.Document(doc)
        } catch {
            throw XML.Error.syntax(message: "\(error)", line: 0, column: 0)
        }
    }

    @inlinable
    public func callAsFunction<Bytes>(_ bytes: Bytes) throws(XML.Error) -> XML.Document
    where Bytes: Swift.Collection<UInt8>, Bytes: Sendable {
        do throws(W3C.XML.Parse.Error) {
            let doc = try W3C.XML.parse(bytes, maxDepth: depth)
            return XML.Document(doc)
        } catch {
            throw XML.Error.syntax(message: "\(error)", line: 0, column: 0)
        }
    }
}

extension XML.Parse {

    @inlinable
    public func prepared(maxDepth: Cardinal = 10000) -> XML.Prepared {
        XML.Prepared(maxDepth: Int(clamping: maxDepth))
    }

    @available(*, deprecated, message: "rewrite: prepared(maxDepth: Cardinal(UInt(clamping: $0)))")
    @inlinable
    public func prepared(maxDepth: some BinaryInteger) -> XML.Prepared {
        prepared(maxDepth: Cardinal(UInt(clamping: maxDepth)))
    }
}

extension XML.Parse {

    @inlinable
    public func located(maxDepth: Cardinal = 10000) -> XML.Located {
        XML.Located(maxDepth: Int(clamping: maxDepth))
    }

    @available(*, deprecated, message: "rewrite: located(maxDepth: Cardinal(UInt(clamping: $0)))")
    @inlinable
    public func located(maxDepth: some BinaryInteger) -> XML.Located {
        located(maxDepth: Cardinal(UInt(clamping: maxDepth)))
    }
}

extension XML.Parse {

    @inlinable
    public func fragment(_ string: String) throws(XML.Error) -> XML {
        try XML.fragment(string)
    }
}
