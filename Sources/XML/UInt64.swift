extension UInt64: XML.Coded {

    public static var markup: XML.Coder<UInt64> { .init(scalar: UInt64.self) }
}
