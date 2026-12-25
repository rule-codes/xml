extension UInt: XML.Coded {

    public static var markup: XML.Coder<UInt> { .init(scalar: UInt.self) }
}
