extension Double {

    @inlinable
    public init?(_ xml: XML) {
        guard !xml.isNull else { return nil }
        let text = xml.raw.textContent
        guard !text.isEmpty else { return nil }
        self.init(text)
    }
}

extension Double: XML.Coded {

    public static var markup: XML.Coder<Double> { .init(scalar: Double.self) }
}
