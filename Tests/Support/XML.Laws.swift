public import XML

extension XML {

    public enum Laws {}
}

extension XML.Laws {

    public static func coded<Value: XML.Coded & Equatable>(
        _ value: Value,
        as tag: XML.Tag
    ) throws(XML.Error) -> Bool {
        try Value(xml: value.xml(as: tag)) == value
    }
}
