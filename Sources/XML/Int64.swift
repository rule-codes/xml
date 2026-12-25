extension Int64: XML.Coded {

    public static var markup: XML.Coder<Int64> { .init(scalar: Int64.self) }
}
