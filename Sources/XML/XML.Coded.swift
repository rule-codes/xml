extension XML {

    public protocol Coded {

        static var markup: XML.Coder<Self> { get }
    }
}

extension XML.Coded {

    public init(xml: XML) throws(XML.Error) {
        self = try Self.markup.read(xml)
    }

    public func xml(as tag: XML.Tag) throws(XML.Error) -> XML {
        try Self.markup.element(self, as: tag)
    }
}
