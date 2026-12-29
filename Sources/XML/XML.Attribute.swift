public import W3C_XML

extension XML {

    public struct Attribute: Sendable, Hashable {
        public var name: W3C.XML.Name
        public var value: Swift.String

        public init(name: W3C.XML.Name, value: Swift.String) {
            self.name = name
            self.value = value
        }
    }
}
