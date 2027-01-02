import Testing
import XML
import XML_Test_Support

@Suite struct `XML.Laws Tests` {
    struct Forgetful: XML.Coded, Equatable {
        var count: Int

        static var markup: XML.Coder<Self> {
            .init(
                read: { (_: XML) throws(XML.Error) in Self(count: 0) },
                write: { (_: Self, _: inout XML) throws(XML.Error) in }
            )
        }
    }

    static let tag = XML.Tag("Value")

    @Test
    func `a coded value reads back as it was written`() throws {
        #expect(try XML.Laws.coded(42, as: Self.tag))
        #expect(try XML.Laws.coded("a & b", as: Self.tag))
        #expect(try XML.Laws.coded(true, as: Self.tag))
    }

    @Test
    func `a coder that writes nothing breaks the law`() throws {
        #expect(try !XML.Laws.coded(Forgetful(count: 1), as: Self.tag))
    }
}
