import W3C_XML

extension XML: ExpressibleByStringLiteral {

    @inlinable
    public init(stringLiteral value: String) {
        do throws(Self.Error) {
            self = try Self.fragment(value)
        } catch {
            preconditionFailure()
        }
    }
}

extension XML: ExpressibleByStringInterpolation {
    public struct StringInterpolation: StringInterpolationProtocol {
        @usableFromInline
        var result: String = ""

        @inlinable
        public init(literalCapacity: Int, interpolationCount: Int) {
            result.reserveCapacity(literalCapacity)
        }
    }

    @inlinable
    public init(stringInterpolation: StringInterpolation) {
        do throws(Self.Error) {
            self = try Self.fragment(stringInterpolation.result)
        } catch {
            preconditionFailure()
        }
    }
}

extension XML.StringInterpolation {
    @inlinable
    public mutating func appendLiteral(_ literal: String) {
        result += literal
    }

    @inlinable
    public mutating func appendInterpolation(_ value: String) throws(XML.Error) {
        if let scalar = Self.refused(in: value) {
            throw .encoding("U+\(String(scalar.value, radix: 16, uppercase: true)) is not an XML character")
        }
        var rest = value.utf8[...]
        while let index = rest.firstIndex(where: { Self.reference(to: $0) != nil }) {
            result += Substring(rest[..<index])
            if let reference = Self.reference(to: rest[index]) { result += reference }
            rest = rest[index...].dropFirst()
        }
        result += Substring(rest)
    }

    @usableFromInline
    static func reference(to byte: UInt8) -> String? {
        switch byte {
        case 0x09: "&#9;"
        case 0x0A: "&#10;"
        case 0x0D: "&#13;"
        case 0x22: "&quot;"
        case 0x26: "&amp;"
        case 0x27: "&apos;"
        case 0x3C: "&lt;"
        case 0x3E: "&gt;"
        default: nil
        }
    }

    @usableFromInline
    static func refused(in value: String) -> Unicode.Scalar? {
        value.unicodeScalars.first { !W3C.XML.isChar($0) }
    }
}

extension XML.StringInterpolation: Swift.Sendable {}
extension XML.StringInterpolation: Swift.Equatable {}
extension XML.StringInterpolation: Swift.Hashable {}
