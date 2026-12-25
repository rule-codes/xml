extension XML.Coded where Self: RawRepresentable, RawValue == String {

    public static var markup: XML.Coder<Self> {
        .init(
            text: { (text: String) throws(XML.Error) in
                guard let value = Self(rawValue: text) else { throw .typeMismatch(expected: "\(Self.self)", got: text) }
                return value
            },
            write: { (value: Self) throws(XML.Error) in raw(value) }
        )
    }

    private static func raw(_ value: Self) -> String { value.rawValue }
}
