extension Int32: XML.Coded {

    public static var markup: XML.Coder<Int32> { .init(scalar: Int32.self) }
}
