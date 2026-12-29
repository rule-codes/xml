import Testing

@testable import XML

@Test
func `element construction preserves and escapes ordered attributes`() throws {
    let xml = XML.element(
        "FileRef",
        attributes: [
            .init(name: "location", value: "group:a&b"),
            .init(name: "kind", value: "package"),
        ]
    )

    #expect(try xml.serialize() == "<FileRef location=\"group:a&amp;b\" kind=\"package\"/>")
}
