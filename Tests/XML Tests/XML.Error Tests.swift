import Testing

@testable import XML

@Suite
struct `XML.Error Tests` {
    @Test(arguments: ["\n", "\r\n", "\r"])
    func `a syntax error has the line and column of the mistake`(lineEnd: String) {
        let text = "<a>世😀\(lineEnd)é<b>é</c></a>"
        let string = #expect(throws: XML.Error.self) { _ = try XML.parse(text) }
        #expect(string == .syntax(message: "Mismatched tags: opened 'b' but closed 'c'", line: 2, column: 8))
        let bytes = #expect(throws: XML.Error.self) { _ = try XML.parse(Array(text.utf8)) }
        #expect(bytes == string)
        let fragment = #expect(throws: XML.Error.self) { _ = try XML.fragment(text) }
        #expect(fragment == string)
    }

    @Test
    func `the description names the line and column once`() {
        let error = #expect(throws: XML.Error.self) { _ = try XML.parse("<é>\n&other;</é>") }
        #expect(error.map { "\($0)" } == "XML syntax error at line 2, column 1: Unknown entity reference: &other;")
    }
}
