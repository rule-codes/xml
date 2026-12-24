#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import W3C_XML
    import XML

    extension Allocations {
        static let document = "<a b=\"c\"><d>e</d></a>"
        static let bytes = Swift.Array(document.utf8)
        static let words = ["a", "b"]
        static let word: String? = "a"
        static let attributes = [XML.Attribute(name: "a", value: "b")]

        @Test
        func `scalar serialize holds its content array`() {
            Self.record("Int.serialize(_:)", expected: 1) { Benchmark.consume(Int.serialize(1)) }
            Self.record("Double.serialize(_:)", expected: 1) { Benchmark.consume(Double.serialize(1.5)) }
            Self.record("String.serialize(_:)", expected: 1) { Benchmark.consume(String.serialize("a")) }
            Self.record("Optional.serialize(_:)", expected: 1) {
                Benchmark.consume(String?.serialize(Self.word))
            }
            Self.record("XML.Serializable.xml", expected: 1) { Benchmark.consume("a".xml) }
        }

        @Test
        func `Array.serialize holds one content array and one for each element`() {
            Self.record("Array.serialize(_:)", expected: 3) {
                Benchmark.consume([String].serialize(Self.words))
            }
        }

        @Test
        func `XML.element holds its content or attribute array`() {
            Self.record("XML.element(_:text:)", expected: 1) {
                Benchmark.consume(XML.element("a", text: "b"))
            }
            Self.record("XML.element(_:attributes:children:)", expected: 1) {
                Benchmark.consume(XML.element("a", attributes: Self.attributes))
            }
        }

        @Test
        func `XML.parse adds nothing to W3C.XML.Document`() {
            let parse = Self.calls("W3C.XML.Document.init(_: String)") {
                do { Benchmark.consume(try W3C.XML.Document(Self.document)) } catch {}
            }
            Self.record("XML.parse(_: String)", expected: parse) {
                do { Benchmark.consume(try XML.parse(Self.document)) } catch {}
            }
        }

        @Test
        func `XML.parse of bytes adds nothing to W3C.XML.Document`() {
            let parse = Self.calls("W3C.XML.Document.init(_: Bytes)") {
                do { Benchmark.consume(try W3C.XML.Document(Self.bytes)) } catch {}
            }
            Self.record("XML.parse(_: Bytes)", expected: parse) {
                do { Benchmark.consume(try XML.parse(Self.bytes)) } catch {}
            }
        }

        @Test
        func `XML.fragment adds nothing to W3C.XML.fragment`() {
            let fragment = Self.calls("W3C.XML.fragment(_:)") {
                do { Benchmark.consume(try W3C.XML.fragment(Self.document)) } catch {}
            }
            Self.record("XML.fragment(_:)", expected: fragment) {
                do { Benchmark.consume(try XML.fragment(Self.document)) } catch {}
            }
        }
    }
#endif
