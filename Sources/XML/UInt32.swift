extension UInt32: XML.Coded {

    public static var markup: XML.Coder<UInt32> { .init(scalar: UInt32.self) }
}
