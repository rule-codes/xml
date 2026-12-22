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
    public mutating func appendInterpolation(_ value: String) {

        result += W3C.XML.Entity.escapeText(value)
    }
}

extension XML.StringInterpolation: Swift.Sendable {}
extension XML.StringInterpolation: Swift.Equatable {}
extension XML.StringInterpolation: Swift.Hashable {}
