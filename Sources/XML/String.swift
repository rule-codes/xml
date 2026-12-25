extension String {

    @inlinable
    public init(_ xml: XML) {
        self = xml.raw.textContent
    }
}

extension String: XML.Coded {

    public static var markup: XML.Coder<String> { .init(text: { $0 }, write: { $0 }) }
}

extension String {

    var trimmed: String {
        let isBlank = { (character: Character) in [" ", "\t", "\n", "\r", "\r\n"].contains(character) }
        return String(drop(while: isBlank).reversed().drop(while: isBlank).reversed())
    }
}
