import W3C_XML

extension XML {

    public struct Member<Value>: Sendable {

        private let absent: @Sendable () throws(XML.Error) -> Value

        private let find: @Sendable (XML) throws(XML.Error) -> Value?

        private let put: @Sendable (Value, inout XML) throws(XML.Error) -> Void
    }
}

extension XML.Member {

    public init(_ tag: XML.Tag, _ coder: XML.Coder<Value>) {
        self.init(
            absent: { () throws(XML.Error) in throw .elementNotFound(name: tag.name.qualified) },
            find: { (xml: XML) throws(XML.Error) in
                guard let child = xml.raw.child(tag.name.local) else { return nil }
                return try coder.read(XML(child))
            },
            put: { (value: Value, xml: inout XML) throws(XML.Error) in xml.append(try coder.element(value, as: tag)) }
        )
    }

    public init(attribute tag: XML.Tag, _ coder: XML.Coder<Value>) {
        self.init(
            absent: { () throws(XML.Error) in throw .attributeNotFound(name: tag.name.qualified) },
            find: { (xml: XML) throws(XML.Error) in
                guard let text = xml.raw.attribute(tag.name.qualified) ?? xml.raw.attribute(local: tag.name.local) else { return nil }
                return try coder.read(XML.element(tag.name.local, text: text))
            },
            put: { (value: Value, xml: inout XML) throws(XML.Error) in
                let text = String(try coder.element(value, as: tag))
                xml.raw.attributes.append(W3C.XML.Attribute(name: tag.name, value: text))
                if let namespace = tag.declaration, !xml.raw.namespaces.contains(namespace) { xml.raw.namespaces.append(namespace) }
            }
        )
    }

    public init(text coder: XML.Coder<Value>) {
        self.init(
            absent: { () throws(XML.Error) in try coder.read(XML.element("text")) },
            find: { (xml: XML) throws(XML.Error) in try coder.read(xml) },
            put: { (value: Value, xml: inout XML) throws(XML.Error) in try coder.write(value, &xml) }
        )
    }

    public init(_ tag: XML.Tag, _ coder: XML.Coder<Value>, within outer: XML.Tag) {
        let member = XML.Member(tag, coder)
        self.init(
            absent: { () throws(XML.Error) in try member.absent() },
            find: { (xml: XML) throws(XML.Error) in
                guard let element = xml.raw.child(outer.name.local) else { return nil }
                return try member.find(XML(element))
            },
            put: { (value: Value, xml: inout XML) throws(XML.Error) in
                let index = xml.raw.content.lastIndex { $0.element?.name == outer.name }
                var element = index.flatMap { xml.raw.content[$0].element }.map(XML.init) ?? outer.element
                try member.put(value, &element)
                guard let index else { return xml.append(element) }
                xml.raw.content[index] = .element(element.raw)
            }
        )
    }

    public init<Element>(each tag: XML.Tag, _ coder: XML.Coder<Element>) where Value == [Element] {
        self.init(
            absent: { [] },
            find: { (xml: XML) throws(XML.Error) in
                let children = xml.raw.children(tag.name.local)
                guard !children.isEmpty else { return nil }
                return try children.map { child throws(XML.Error) in try coder.read(XML(child)) }
            },
            put: { (elements: [Element], xml: inout XML) throws(XML.Error) in
                for element in elements { xml.append(try coder.element(element, as: tag)) }
            }
        )
    }

    public init<Entry>(
        entries tag: XML.Tag,
        key: XML.Tag,
        value: XML.Tag,
        _ coder: XML.Coder<Entry>
    ) where Value == [String: Entry] {
        let keys = XML.Member<String>(key, String.markup)
        let values = XML.Member<Entry>(value, coder)
        self.init(
            absent: { [:] },
            find: { (xml: XML) throws(XML.Error) in
                let children = xml.raw.children(tag.name.local)
                guard !children.isEmpty else { return nil }
                var entries: [String: Entry] = [:]
                for child in children { entries[try keys.required(in: XML(child))] = try values.required(in: XML(child)) }
                return entries
            },
            put: { (entries: [String: Entry], xml: inout XML) throws(XML.Error) in
                for (name, entry) in entries.sorted(by: { $0.key < $1.key }) {
                    var element = tag.element
                    try keys.write(name, into: &element)
                    try values.write(entry, into: &element)
                    xml.append(element)
                }
            }
        )
    }
}

extension XML.Member {

    public func optional(in xml: XML) throws(XML.Error) -> Value? { try find(xml) }

    public func required(in xml: XML) throws(XML.Error) -> Value {
        guard let value = try find(xml) else { return try absent() }
        return value
    }

    public func write(_ value: Value?, into xml: inout XML) throws(XML.Error) {
        if let value { try put(value, &xml) }
    }
}
