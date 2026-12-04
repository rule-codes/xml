public import Ordinal

extension XML.Located {
    /// A parse error with the position, in bytes from the start of the input, where it was found.
    public struct Error: Swift.Error, Sendable, Hashable {

        public let error: XML.Error

        public let offset: Ordinal

        @inlinable
        public init(_ error: XML.Error, at offset: Ordinal) {
            self.error = error
            self.offset = offset
        }
    }
}

extension XML.Located.Error {

    @available(*, deprecated, message: "rewrite: XML.Located.Error($0, at: Ordinal(UInt(clamping: $1)))")
    @inlinable
    public init(_ error: XML.Error, at offset: some BinaryInteger) {
        self.init(error, at: Ordinal(UInt(clamping: offset)))
    }
}

extension XML.Located.Error: CustomStringConvertible {
    public var description: String {
        "at byte \(offset): \(error)"
    }
}

extension XML {
    @available(*, deprecated, renamed: "XML.Located.Error")
    public typealias LocatedError = XML.Located.Error
}
