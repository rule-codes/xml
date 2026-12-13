public import Ordinal

extension XML.Located {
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

extension XML.Located.Error: CustomStringConvertible {
    public var description: String {
        "at byte \(offset): \(error)"
    }
}
