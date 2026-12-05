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
            let doc = try W3C.XML.parse(string, depth: Cardinal(UInt(clamping: depth)))
            return XML.Document(doc)
        } catch {
            throw XML.Error.syntax(message: "\(error)", line: 0, column: 0)
        }
    }

    @inlinable
    public func callAsFunction<Bytes>(_ bytes: Bytes) throws(XML.Error) -> XML.Document
    where Bytes: Swift.Collection<UInt8>, Bytes: Sendable {
        do throws(W3C.XML.Parse.Error) {
            let doc = try W3C.XML.parse(bytes, depth: Cardinal(UInt(clamping: depth)))
            return XML.Document(doc)
        } catch {
            throw XML.Error.syntax(message: "\(error)", line: 0, column: 0)
        }
    }
}

extension XML.Parse {

    @inlinable
    public func prepared(depth: Cardinal = 10000) -> XML.Prepared {
        XML.Prepared(depth: Int(clamping: depth))
    }

    @available(*, deprecated, renamed: "prepared(depth:)")
    @inlinable
    public func prepared(maxDepth: Cardinal) -> XML.Prepared {
        prepared(depth: maxDepth)
    }

    @available(*, deprecated, message: "rewrite: prepared(depth: Cardinal(UInt(clamping: $0)))")
    @_disfavoredOverload
    @inlinable
    public func prepared(maxDepth: some BinaryInteger) -> XML.Prepared {
        prepared(depth: Cardinal(UInt(clamping: maxDepth)))
    }
}

extension XML.Parse {

    @inlinable
    public func located(depth: Cardinal = 10000) -> XML.Located {
        XML.Located(depth: Int(clamping: depth))
    }

    @available(*, deprecated, renamed: "located(depth:)")
    @inlinable
    public func located(maxDepth: Cardinal) -> XML.Located {
        located(depth: maxDepth)
    }

    @available(*, deprecated, message: "rewrite: located(depth: Cardinal(UInt(clamping: $0)))")
    @_disfavoredOverload
    @inlinable
    public func located(maxDepth: some BinaryInteger) -> XML.Located {
        located(depth: Cardinal(UInt(clamping: maxDepth)))
    }
}

extension XML.Parse {

    @inlinable
    public func fragment(_ string: String) throws(XML.Error) -> XML {
        try XML.fragment(string)
    }
}
