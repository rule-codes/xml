extension XML: XML.Coded {

    public static var markup: XML.Coder<XML> {
        .init(
            read: { (xml: XML) throws(XML.Error) in xml },
            write: { (value: XML, xml: inout XML) throws(XML.Error) in
                xml.raw.namespaces.append(contentsOf: value.raw.namespaces.filter { !xml.raw.namespaces.contains($0) })
                xml.raw.attributes.append(contentsOf: value.raw.attributes)
                xml.raw.content.append(contentsOf: value.raw.content)
            }
        )
    }
}
