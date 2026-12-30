public import Coder
import W3C_XML

extension XML {

    public struct Coder<Output>: Sendable {

        public let read: @Sendable (XML) throws(XML.Error) -> Output

        public let write: @Sendable (Output, inout XML) throws(XML.Error) -> Void

        public init(
            read: @escaping @Sendable (XML) throws(XML.Error) -> Output,
            write: @escaping @Sendable (Output, inout XML) throws(XML.Error) -> Void
        ) {
            self.read = read
            self.write = write
        }
    }
}

extension XML.Coder: Coder::Coding {

    public typealias Input = XML

    public typealias Buffer = XML

    public typealias Failure = XML.Error

    public typealias Body = Never

    public func parse(_ input: inout XML) throws(XML.Error) -> Output { try read(input) }

    public func serialize(_ output: borrowing Output, into buffer: inout XML) throws(XML.Error) { try write(copy output, &buffer) }
}

extension XML.Coder {

    public func element(_ output: Output, as tag: XML.Tag) throws(XML.Error) -> XML {
        var element = tag.element
        try write(output, &element)
        return element
    }
}

extension XML.Coder {

    public init(
        text read: @escaping @Sendable (String) throws(XML.Error) -> Output,
        write: @escaping @Sendable (Output) throws(XML.Error) -> String
    ) {
        self.init(
            read: { (xml: XML) throws(XML.Error) in try read(String(xml)) },
            write: { (value: Output, xml: inout XML) throws(XML.Error) in
                let text = try write(value)
                if !text.isEmpty { xml.raw.content.append(.text(text)) }
            }
        )
    }

    public init(_ member: XML.Member<Output>) {
        self.init(
            read: { (xml: XML) throws(XML.Error) in try member.required(in: xml) },
            write: { (value: Output, xml: inout XML) throws(XML.Error) in try member.write(value, into: &xml) }
        )
    }

    public init(scalar: Output.Type) where Output: LosslessStringConvertible {
        self.init(
            text: { (text: String) throws(XML.Error) in
                guard let value = Output(text.trimmed) else { throw .typeMismatch(expected: "\(Output.self)", got: text) }
                return value
            },
            write: { (value: Output) throws(XML.Error) in value.description }
        )
    }
}

extension XML.Coder {

    public static func list<Element>(_ tag: XML.Tag, _ element: XML.Coder<Element>) -> Self where Output == [Element] {
        let items = XML.Member(each: tag, element)
        return .init(
            read: { (xml: XML) throws(XML.Error) in try items.required(in: xml) },
            write: { (elements: Output, xml: inout XML) throws(XML.Error) in try items.write(elements, into: &xml) }
        )
    }

    public static func dictionary<Value>(_ value: XML.Coder<Value>, besides stated: Set<String> = []) -> Self where Output == [String: Value] {
        .init(
            read: { (xml: XML) throws(XML.Error) in
                var entries: [String: Value] = [:]
                for child in xml.children() where !stated.contains(child.element.name) { entries[child.element.name] = try value.read(child) }
                return entries
            },
            write: { (entries: Output, xml: inout XML) throws(XML.Error) in
                for (key, entry) in entries.sorted(by: { $0.key < $1.key }) {
                    guard !stated.contains(key) else { throw .typeMismatch(expected: "an element without a member of its own", got: key) }
                    let name: W3C.XML.Name
                    do throws(W3C.XML.Name.Error) {
                        name = try W3C.XML.Name(local: key)
                    } catch {
                        throw .name(error)
                    }
                    xml.append(try value.element(entry, as: XML.Tag(name)))
                }
            }
        )
    }

    public static func entries<Value>(
        _ tag: XML.Tag,
        key: XML.Tag,
        value: XML.Tag,
        _ coder: XML.Coder<Value>
    ) -> Self where Output == [String: Value] {
        let entries = XML.Member(entries: tag, key: key, value: value, coder)
        return .init(
            read: { (xml: XML) throws(XML.Error) in try entries.required(in: xml) },
            write: { (values: Output, xml: inout XML) throws(XML.Error) in try entries.write(values, into: &xml) }
        )
    }
}
