public import W3C_XML

extension XML {

    public enum Error: Swift.Error, Hashable {

        case syntax(message: String, line: Int, column: Int)

        case encoding(String)

        case name(W3C.XML.Name.Error)

        case write(W3C.XML.Encode.Error)

        case depth(limit: Int)

        case empty

        case elementNotFound(name: String)

        case attributeNotFound(name: String)

        case typeMismatch(expected: String, got: String)
    }
}

extension XML.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .syntax(let message, let line, let column):
            return "XML syntax error at line \(line), column \(column): \(message)"

        case .encoding(let message):
            return "XML encoding error: \(message)"

        case .name(let error):
            return "XML name error: \(error)"

        case .write(let error):
            return "XML write error: \(error)"

        case .depth(let limit):
            return "XML depth limit (\(limit)) exceeded"

        case .empty:
            return "Empty XML input"

        case .elementNotFound(let name):
            return "XML element '\(name)' not found"

        case .attributeNotFound(let name):
            return "XML attribute '\(name)' not found"

        case .typeMismatch(let expected, let got):
            return "XML type mismatch: expected \(expected), got \(got)"
        }
    }
}

extension XML.Error {

    @usableFromInline
    internal static func syntax(_ error: W3C.XML.Parse.Error) -> Self {
        .syntax(
            message: "\(error.reason)",
            line: Int(clamping: error.position.location.line.underlying),
            column: Int(bitPattern: error.position.location.column)
        )
    }
}
