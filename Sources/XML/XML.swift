internal import Array
internal import Buffer_Linear
internal import Buffer_Sharing
public import Ordinal
public import W3C_XML

@dynamicMemberLookup
public struct XML: Sendable, Hashable {

    @usableFromInline
    internal var raw: W3C.XML.Element

    @usableFromInline
    internal var placeholder: Bool

    @inlinable
    public init(_ raw: W3C.XML.Element) {
        self.raw = raw
        self.placeholder = false
    }
}

extension XML {

    @usableFromInline
    internal static var null: XML {
        var xml = XML(W3C.XML.Element(name: "_null"))
        xml.placeholder = true
        return xml
    }
}

extension XML {

    @inlinable
    public static func element(_ name: W3C.XML.Name) -> XML {
        XML(W3C.XML.Element(name: name))
    }

    @inlinable
    public static func element(_ name: W3C.XML.Name, text: String) -> XML {
        XML(
            W3C.XML.Element(
                name: name,
                content: [.text(text)]
            )
        )
    }

    @inlinable
    public static func element(_ name: W3C.XML.Name, children: [XML]) -> XML {
        XML(
            W3C.XML.Element(
                name: name,
                content: children.map { .element($0.raw) }
            )
        )
    }

    @inlinable
    public static func element(
        _ name: W3C.XML.Name,
        attributes: [Attribute],
        children: [XML] = []
    ) -> XML {
        XML(
            W3C.XML.Element(
                name: name,
                attributes: attributes.map {
                    W3C.XML.Attribute(name: $0.name, value: $0.value)
                },
                content: children.map { .element($0.raw) }
            )
        )
    }
}

extension XML {

    @inlinable
    public subscript(name: String) -> XML {
        raw.child(name).map(Self.init) ?? .null
    }

    @inlinable
    public subscript(position: Ordinal) -> XML {
        let allChildren = raw.children
        let index = Int(bitPattern: position)
        guard index >= 0 && index < allChildren.count else {
            return .null
        }
        return XML(allChildren[index])
    }
}

extension XML {

    @inlinable
    public subscript(dynamicMember member: String) -> XML {
        self[member]
    }
}

extension XML {

    @inlinable
    public var isNull: Bool {
        placeholder
    }

    @inlinable
    public var optional: XML? {
        isNull ? nil : self
    }
}

extension XML {

    @inlinable
    public static func parse(_ string: String) throws(Self.Error) -> XML.Document {
        do throws(W3C.XML.Parse.Error) {
            let doc = try W3C.XML.Document(string)
            return Self.Document(doc)
        } catch {
            throw Self.Error.syntax(error)
        }
    }

    @inlinable
    public static func parse<Bytes>(_ bytes: Bytes) throws(Self.Error) -> XML.Document
    where Bytes: Swift.Collection<UInt8>, Bytes: Sendable {
        do throws(W3C.XML.Parse.Error) {
            let doc = try W3C.XML.Document(bytes)
            return Self.Document(doc)
        } catch {
            throw Self.Error.syntax(error)
        }
    }

    @inlinable
    public static func fragment(_ string: String) throws(Self.Error) -> XML {
        do throws(W3C.XML.Parse.Error) {
            let element = try W3C.XML.fragment(string)
            return XML(element)
        } catch {
            throw Self.Error.syntax(error)
        }
    }
}

extension XML {

    @inlinable
    public var serialize: Serialize {
        Serialize(xml: self)
    }
}

extension XML {

    @inlinable
    public var count: Int {
        raw.children.count
    }
}

extension XML: CustomStringConvertible {
    public var description: String {
        do throws(XML.Error) {
            return try serialize()
        } catch {
            return ""
        }
    }
}

extension XML {

    public mutating func append(_ child: XML) {
        raw.content.append(.element(child.raw))
    }
}
