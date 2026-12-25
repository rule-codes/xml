extension Int {

    @inlinable
    public init?(_ xml: XML) {
        guard !xml.isNull else { return nil }
        let text = xml.raw.textContent
        guard !text.isEmpty else { return nil }
        self.init(text)
    }
}

extension Int: XML.Coded {

    public static var markup: XML.Coder<Int> { .init(scalar: Int.self) }
}
