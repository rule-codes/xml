import Standard_Library_Extensions_Test_Support
import Stream_Test_Support
import Testing

@testable import XML

private typealias Messages = Stream.Messages<Stream.Memory.Reader, Stream.Lines<XML.Document, XML.Error>>

private func bytes(_ text: String) -> [Byte] {
    text.utf8.map { Byte(bitPattern: $0) }
}

private func document(_ text: String) throws(XML.Error) -> XML.Document {
    try XML.parse(text)
}

private func failure(_ text: String) -> XML.Error {
    do throws(XML.Error) {
        _ = try XML.parse(text)
    } catch {
        return error
    }
    preconditionFailure("\(text) parsed")
}

@Suite(.hang)
struct `Stream Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}

    @Test
    func `The decoder keeps the laws of a stream`() async throws {
        let first = try document("<item><id>1</id></item>")
        let second = try document("<?xml version=\"1.0\"?><item><id>2</id></item>")
        let examples: [(bytes: [Byte], message: Result<XML.Document, XML.Error>)] = [
            (bytes("<item><id>1</id></item>\n"), .success(first)),
            (bytes("<?xml version=\"1.0\"?><item><id>2</id></item>\r\n"), .success(second)),
            (bytes("not valid xml\n"), .failure(failure("not valid xml"))),
        ]
        #expect(await Stream.Laws.pieces(of: XML.ND.decoder, examples) == nil)
        #expect(await Stream.Laws.limit(of: XML.ND.decoder, examples[1]) == nil)
        #expect(await Stream.Laws.skipping(of: XML.ND.decoder, bytes("\r\n"), examples[0]) == nil)
        #expect(await Stream.Laws.skipping(of: XML.ND.decoder, bytes("\n"), examples[0]) == nil)
        for example in examples {
            #expect(await Stream.Laws.surrender(of: XML.ND.decoder, example) == nil)
        }
    }
}

extension `Stream Tests`.Unit {

    @Test
    func `Each line gives one document, and the last needs no line end`() async throws {
        let pair = Stream.Memory.pair()
        let input = "<item><id>1</id></item>\n\n<item><id>2</id></item>\r\n<item><id>3</id></item>"
        #expect(await Stream.Laws.finish(pair.first.writer, sending: bytes(input)) == nil)
        var messages = Stream.Messages(pair.second.reader, XML.ND.decoder, limit: 1024)
        var ids: [String] = []
        while let message = try await messages.next() {
            ids.append(try message.get().root["id"].text())
        }
        #expect(ids == ["1", "2", "3"])
    }

    @Test
    func `A bad line between two good ones is a failure, and the stream goes on`() async throws {
        let pair = Stream.Memory.pair()
        let input = "<a>1</a>\nnot valid xml\n<a>3</a>\n"
        #expect(await Stream.Laws.finish(pair.first.writer, sending: bytes(input)) == nil)
        var messages = Stream.Messages(pair.second.reader, XML.ND.decoder, limit: 1024)
        var results: [Result<XML.Document, XML.Error>] = []
        while let message = try await messages.next() { results.append(message) }
        #expect(results == [.success(try document("<a>1</a>")), .failure(failure("not valid xml")), .success(try document("<a>3</a>"))])
    }
}

extension `Stream Tests`.`Edge Case` {

    @Test
    func `A CR in the middle of a line goes to the parser, which reads it as a line end`() async throws {
        let pair = Stream.Memory.pair()
        #expect(await Stream.Laws.finish(pair.first.writer, sending: bytes("<a>x\ry</a>\n")) == nil)
        var messages = Stream.Messages(pair.second.reader, XML.ND.decoder, limit: 1024)
        let first = try await messages.next()
        #expect(try first?.get().root.text() == "x\ny")
        let end = try await messages.next()
        #expect(end == nil)
    }

    @Test
    func `A source that fails after the first of two documents throws, and is no end`() async throws {
        let pair = Stream.Memory.pair()
        var writer = pair.first.writer
        try await writer.write(bytes("<a>1</a>\n<a>2").span)
        _ = consume writer
        var messages = Stream.Messages(pair.second.reader, XML.ND.decoder, limit: 1024)
        let first = try await messages.next()
        #expect(first == .success(try document("<a>1</a>")))
        do throws(Messages.Failure) {
            _ = try await messages.next()
            Issue.record("a source that failed looked like a document or an end")
        } catch {
            let cut = if case .below(.cut) = error { true } else { false }
            #expect(cut)
        }
    }

    @Test
    func `A rest that does not parse at the end throws`() async throws {
        let pair = Stream.Memory.pair()
        #expect(await Stream.Laws.finish(pair.first.writer, sending: bytes("<a>1</a>\n<a>2")) == nil)
        var messages = Stream.Messages(pair.second.reader, XML.ND.decoder, limit: 1024)
        let first = try await messages.next()
        #expect(first == .success(try document("<a>1</a>")))
        do throws(Messages.Failure) {
            _ = try await messages.next()
            Issue.record("a cut document looked like a document or an end")
        } catch {
            let failed = if case .message = error { true } else { false }
            #expect(failed)
        }
    }
}
