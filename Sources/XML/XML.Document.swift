import W3C_XML

extension XML {

    public struct Document: Sendable, Hashable {

        @usableFromInline
        internal var raw: W3C.XML.Document

        @inlinable
        public init(_ raw: W3C.XML.Document) {
            self.raw = raw
        }

        @inlinable
        public init(root: XML) {
            self.raw = W3C.XML.Document(root: root.raw)
        }

        @inlinable
        public init(
            version: W3C.XML.Declaration.Version = .v1_0,
            encoding: String? = "UTF-8",
            root: XML
        ) {
            self.raw = W3C.XML.Document(
                declaration: W3C.XML.Declaration(
                    version: version,
                    encoding: encoding
                ),
                root: root.raw
            )
        }
    }
}

extension XML.Document {

    @inlinable
    public var root: XML {
        XML(raw.root)
    }
}

extension XML.Document {

    @inlinable
    public var serialize: Serialize {
        Serialize(document: self)
    }
}

extension XML.Document: CustomStringConvertible {
    public var description: String {
        do throws(XML.Error) {
            return try serialize()
        } catch {
            return ""
        }
    }
}
