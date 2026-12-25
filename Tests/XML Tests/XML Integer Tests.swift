import Testing
import XML

@Suite
struct `XML Integer Tests` {
    @Test
    func `the largest unsigned 64-bit number is read and written whole`() throws {
        var xml = XML.element("n")
        try UInt64.markup.write(UInt64.max, &xml)
        #expect(try UInt64.markup.read(xml) == UInt64.max)
    }

    @Test
    func `a value outside its type is refused`() throws {
        var xml = XML.element("n")
        try Int64.markup.write(Int64(Int32.max) + 1, &xml)
        #expect(throws: XML.Error.self) { try Int32.markup.read(xml) }
        #expect(throws: XML.Error.self) { try UInt32.markup.read(XML.element("n", text: "-1")) }
    }
}
