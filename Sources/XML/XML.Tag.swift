public import IETF_RFC_3987
public import W3C_XML

extension XML {

    public struct Tag: Sendable, Hashable {

        public var name: W3C.XML.Name

        public var namespace: IETF.RFC.`3987`.IRI?

        public init(_ name: W3C.XML.Name, namespace: IETF.RFC.`3987`.IRI? = nil) {
            self.name = name
            self.namespace = namespace
        }

        public init(_ local: StaticString, prefix: StaticString, namespace: IETF.RFC.`3987`.IRI? = nil) {
            self.init(W3C.XML.Name(stringLiteral: "\(prefix):\(local)"), namespace: namespace)
        }
    }
}

extension XML.Tag: ExpressibleByStringLiteral {

    public init(stringLiteral text: String) {
        self.init(W3C.XML.Name(stringLiteral: text))
    }
}

extension XML.Tag {

    var declaration: W3C.XML.Namespace? {
        namespace.map { W3C.XML.Namespace(prefix: name.prefix, uri: $0) }
    }

    var element: XML {
        XML(W3C.XML.Element(name: name, namespaces: declaration.map { [$0] } ?? []))
    }
}

extension XML {

    public init(_ tag: XML.Tag) { self = tag.element }
}
