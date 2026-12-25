extension Bool {

    @inlinable
    public init?(_ xml: XML) {
        guard !xml.isNull else { return nil }
        let text = xml.raw.textContent.lowercased()
        switch text {
        case "true", "yes", "1":
            self = true

        case "false", "no", "0":
            self = false

        default:
            return nil
        }
    }
}

extension Bool: XML.Coded {

    public static var markup: XML.Coder<Bool> {
        .init(
            text: { (text: String) throws(XML.Error) in
                guard let value = Bool(XML.element("flag", text: text.trimmed)) else { throw .typeMismatch(expected: "boolean", got: text) }
                return value
            },
            write: { (value: Bool) throws(XML.Error) in value.description }
        )
    }
}
