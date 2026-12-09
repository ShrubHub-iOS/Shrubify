import Foundation

/// lrc.red publishes line starts in brackets and word boundaries in angle brackets.
enum LrcRedTimedText {
    private static let boundary = try! NSRegularExpression(pattern: #"<([0-9]+:[0-5][0-9](?:\.[0-9]+)?)>"#)

    private static func milliseconds(_ stamp: Substring) -> Int? {
        let parts = stamp.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 2, let minutes = Int(parts[0]), (0...1440).contains(minutes),
              let seconds = Double(parts[1]), (0..<60).contains(seconds) else { return nil }
        return minutes * 60_000 + Int((seconds * 1000).rounded())
    }

    static func parse(_ file: String) -> [LyricsLineDto] {
        file.split(whereSeparator: \.isNewline).compactMap { line in
            guard line.first == "[", let close = line.firstIndex(of: "]"),
                  let start = milliseconds(line[line.index(after: line.startIndex)..<close]) else { return nil }
            let body = String(line[line.index(after: close)...])
            let text = body as NSString
            let markers = boundary.matches(in: body, range: NSRange(location: 0, length: text.length))
            let plain = boundary.stringByReplacingMatches(in: body, range: NSRange(location: 0, length: text.length),
                                                         withTemplate: "").trimmingCharacters(in: .whitespaces)
            guard !plain.isEmpty else { return nil }
            var words: [LyricsWordDto] = []
            var end: Int?
            for (index, marker) in markers.enumerated() {
                let from = NSMaxRange(marker.range)
                let next = index + 1 < markers.count ? markers[index + 1] : nil
                let to = next?.range.location ?? text.length
                guard let time = milliseconds(text.substring(with: marker.range(at: 1))[...]) else { continue }
                if from == text.length { end = time; break }
                let until = next.flatMap { milliseconds(text.substring(with: $0.range(at: 1))[...]) }
                words.append(LyricsWordDto(text: text.substring(with: NSRange(location: from, length: to - from)),
                                          startMs: time, endMs: until))
            }
            let complete = !words.isEmpty && words.map(\.text).joined().trimmingCharacters(in: .whitespaces) == plain
            return LyricsLineDto(content: plain, offsetMs: start, endOffsetMs: end, words: complete ? words : nil)
        }
    }
}
