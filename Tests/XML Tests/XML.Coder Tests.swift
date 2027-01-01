import Testing
import XML

@Suite
struct `XML.Coder Tests` {

    enum Kind: String, XML.Coded {
        case user = "CanonicalUser"
        case group = "Group"
    }

    struct Grant: Hashable, XML.Coded {
        var kind: Kind
        var name: String?
        var tags: [String]
        var parts: [Int64]?
        var labels: [String: Bool]

        static var markup: XML.Coder<Self> {
            let kind = XML.Member(attribute: XML.Tag("type", prefix: "xsi", namespace: "http://www.w3.org/2001/XMLSchema-instance"), Kind.markup)
            let name = XML.Member("Name", String.markup)
            let tags = XML.Member("TagSet", .list("Tag", String.markup))
            let parts = XML.Member(each: "Part", Int64.markup)
            let labels = XML.Member("Labels", .entries("entry", key: "key", value: "value", Bool.markup))
            return .init(
                read: { (xml: XML) throws(XML.Error) in
                    Self(
                        kind: try kind.required(in: xml),
                        name: try name.optional(in: xml),
                        tags: try tags.required(in: xml),
                        parts: try parts.optional(in: xml),
                        labels: try labels.required(in: xml)
                    )
                },
                write: { (value: Self, xml: inout XML) throws(XML.Error) in
                    try kind.write(value.kind, into: &xml)
                    try name.write(value.name, into: &xml)
                    try tags.write(value.tags, into: &xml)
                    try parts.write(value.parts, into: &xml)
                    try labels.write(value.labels, into: &xml)
                }
            )
        }
    }

    static let root = XML.Tag("Grant", namespace: "http://example.com/doc/")

    @Test
    func `A record writes its attribute, its wrapped list and its flattened list`() throws {
        let grant = Grant(kind: .user, name: "a & b", tags: ["x", "y"], parts: [1, 2], labels: ["b": false, "a": true])
        let xml = try grant.xml(as: Self.root)
        #expect(
            try xml.serialize()
                == """
                <Grant xmlns="http://example.com/doc/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:type="CanonicalUser">\
                <Name>a &amp; b</Name><TagSet><Tag>x</Tag><Tag>y</Tag></TagSet><Part>1</Part><Part>2</Part>\
                <Labels><entry><key>a</key><value>true</value></entry><entry><key>b</key><value>false</value></entry></Labels></Grant>
                """
        )
        #expect(try Grant(xml: XML.parse(xml.serialize()).root) == grant)
    }

    @Test
    func `An absent member is nil, and an empty list is not absent`() throws {
        let xml = try XML.parse("<Grant type=\"Group\"><TagSet/><Labels/></Grant>").root
        #expect(try Grant(xml: xml) == Grant(kind: .group, name: nil, tags: [], parts: nil, labels: [:]))
    }

    @Test
    func `A required member that is absent is named`() {
        #expect(throws: XML.Error.elementNotFound(name: "TagSet")) { try Grant(xml: XML.parse("<Grant type=\"Group\"/>").root) }
        #expect(throws: XML.Error.attributeNotFound(name: "xsi:type")) { try Grant(xml: XML.parse("<Grant/>").root) }
    }

    @Test
    func `A prefix is no part of the name read`() throws {
        let text = "<g:Grant xmlns:g=\"http://example.com/doc/\" type=\"Group\"><g:TagSet><g:Tag>x</g:Tag></g:TagSet><g:Labels/></g:Grant>"
        #expect(try Grant(xml: XML.parse(text).root).tags == ["x"])
    }

    @Test
    func `A number may stand between spaces, and other text is refused`() throws {
        #expect(try Int64(xml: "<n> 42\n</n>") == 42)
        #expect(try Double(xml: "<n>1.5</n>") == 1.5)
        #expect(try Bool(xml: "<n>1</n>"))
        #expect(throws: XML.Error.typeMismatch(expected: "Int64", got: "x")) { try Int64(xml: "<n>x</n>") }
        #expect(throws: XML.Error.typeMismatch(expected: "boolean", got: "x")) { try Bool(xml: "<n>x</n>") }
        #expect(throws: XML.Error.typeMismatch(expected: "Kind", got: "Nobody")) { try Kind(xml: "<n>Nobody</n>") }
        #expect(Bool(XML.element("n")["absent"]) == nil)
    }

    @Test
    func `A dictionary names its elements by its keys`() throws {
        let coder = XML.Coder.dictionary(Int.markup)
        let xml = try coder.element(["b": 2, "a": 1], as: "counts")
        #expect(try xml.serialize() == "<counts><a>1</a><b>2</b></counts>")
        #expect(try coder.read(xml) == ["a": 1, "b": 2])
    }

    @Test
    func `A dictionary beside stated elements leaves those alone`() throws {
        let coder = XML.Coder.dictionary(Int.markup, besides: ["name"])
        let xml = try XML.parse("<part><name>bolt</name><width>4</width></part>").root
        #expect(try coder.read(xml) == ["width": 4])
        #expect(try coder.element(["width": 4], as: "part").serialize() == "<part><width>4</width></part>")
        #expect(throws: XML.Error.typeMismatch(expected: "an element without a member of its own", got: "name")) {
            try coder.element(["name": 1], as: "part")
        }
    }

    @Test
    func `An element that is kept as it is takes the name it is written under`() throws {
        let xml = try XML.markup.element(XML.parse("<a k=\"v\">x<b/></a>").root, as: "c")
        #expect(try xml.serialize() == "<c k=\"v\">x<b/></c>")
    }

    @Test
    func `A number is read from an element, and an absent or empty one is no number`() {
        #expect(Int(XML.element("n", text: "-7")) == -7)
        #expect(Double(XML.element("n", text: "1.5")) == 1.5)
        #expect(Int(XML.element("n")) == nil)
        #expect(Double(XML.element("n")) == nil)
        #expect(Int(XML.element("n")["absent"]) == nil)
        #expect(Double(XML.element("n")["absent"]) == nil)
    }

    @Test
    func `An element that is kept as it is is read whole and keeps its namespaces`() throws {
        let root = try XML.parse("<a xmlns:p=\"urn:p\" p:k=\"v\"/>").root
        #expect(try XML(xml: root) == root)
        #expect(try XML.markup.element(root, as: "c").serialize() == "<c xmlns:p=\"urn:p\" p:k=\"v\"/>")
    }

    @Test
    func `A coder parses the element it reads and serializes into the element it writes`() throws {
        var buffer = XML.element("n")
        try UInt.markup.serialize(UInt.max, into: &buffer)
        #expect(try UInt.markup.parse(&buffer) == UInt.max)
    }

    @Test
    func `A member within another element is written into the one that is there`() throws {
        let (first, second) = (XML.Member("a", Int.markup, within: "outer"), XML.Member("b", Int.markup, within: "outer"))
        var xml = XML.element("r")
        try first.write(1, into: &xml)
        try second.write(2, into: &xml)
        #expect(try xml.serialize() == "<r><outer><a>1</a><b>2</b></outer></r>")
        #expect(try second.required(in: xml) == 2)
        #expect(try second.optional(in: "<r><outer/></r>") == nil)
        #expect(try second.optional(in: "<r/>") == nil)
        #expect(throws: XML.Error.elementNotFound(name: "b")) { try second.required(in: "<r/>") }
    }

    @Test
    func `A member of the text stands beside attributes`() throws {
        let (text, unit) = (XML.Member(text: Double.markup), XML.Member(attribute: "unit", String.markup))
        var xml = XML.element("price")
        try text.write(1.5, into: &xml)
        try unit.write("EUR", into: &xml)
        #expect(try xml.serialize() == "<price unit=\"EUR\">1.5</price>")
        #expect(try text.required(in: xml) == 1.5)
        #expect(throws: XML.Error.self) { try text.required(in: "<price/>") }
    }

    @Test
    func `A coder of one member reads and writes that member alone`() throws {
        let coder = XML.Coder(XML.Member(XML.Tag("b", prefix: "p", namespace: "urn:x"), Int.markup))
        let xml = try coder.element(3, as: "a")
        #expect(try xml.serialize() == "<a><p:b xmlns:p=\"urn:x\">3</p:b></a>")
        #expect(try coder.read(xml) == 3)
        #expect(try XML(XML.Tag("a")).serialize() == "<a/>")
    }

    @Test(arguments: ["x><evil/><x", "a b", "", "1a", "p:a", "a:"])
    func `A dictionary key that is not an XML name is refused`(key: String) {
        let coder = XML.Coder.dictionary(String.markup)
        #expect(throws: XML.Error.self) { try coder.element([key: "v"], as: "a") }
    }

    @Test
    func `A text and an attribute holding U+0001 are refused on writing`() throws {
        let text = try XML.Coder.dictionary(String.markup).element(["k": "\u{1}"], as: "a")
        #expect(throws: XML.Error.write(.character("\u{1}"))) { try text.serialize() }
        #expect(String(describing: text).isEmpty)

        let attribute = XML.element("a", attributes: [XML.Attribute(name: "k", value: "\u{1}")])
        #expect(throws: XML.Error.write(.character("\u{1}"))) { try attribute.serialize.bytes() }
        #expect(throws: XML.Error.write(.character("\u{1}"))) { try XML.Document(root: attribute).serialize() }
    }

    @Test
    func `Random keys and values read back equal or are refused`() throws {
        let alphabet = ["a", "Z", "_", ":", "-", ".", "1", " ", "\t", "\n", "\r", "<", ">", "&", "\"", "'", "/", "=", "]", "é", "\u{1}"]
        let coder = XML.Coder.dictionary(String.markup)
        var written = 0
        var state: UInt64 = 0x5EED
        func random() -> String {
            var text = ""
            state = state &* 6_364_136_223_846_793_005 &+ 1
            for _ in 0..<Int((state >> 32) % 6) {
                state = state &* 6_364_136_223_846_793_005 &+ 1
                text += alphabet[Int((state >> 32) % UInt64(alphabet.count))]
            }
            return text
        }
        for _ in 0..<5_000 {
            let entries = [random(): random()]
            let bytes: [UInt8]
            do throws(XML.Error) {
                bytes = try coder.element(entries, as: "r").serialize.bytes()
            } catch {
                continue
            }
            written += 1
            let read = try coder.read(XML.parse(bytes).root)
            #expect(read == entries)
        }
        #expect(written > 100)
    }
}
