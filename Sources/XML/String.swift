extension String {

    @inlinable
    public init(_ xml: XML) {
        self = xml.raw.textContent
    }
}
