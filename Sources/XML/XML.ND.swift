public import Stream

extension XML {

    public enum ND: Sendable {}
}

extension XML.ND {

    public static let decoder = Stream.Lines<XML.Document, XML.Error> { line throws(XML.Error) in
        var bytes: [UInt8] = []
        bytes.reserveCapacity(line.count)
        for index in line.indices { bytes.append(line[index].bitPattern) }
        return try XML.parse(bytes)
    }
}
