import Foundation

enum LrcRedMatches {
    // Spotify puts guests in the title while lrc.red often lists them in the artist field.
    private static let credit = #"(?i)\s*[(\[]\s*(?:feat\.?|ft\.?|featuring|with)\s+([^()\[\]]+)[)\]]"#

    static func searchTitle(_ title: String) -> String {
        let stripped = title.replacingOccurrences(of: credit, with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return stripped.isEmpty ? title : stripped
    }

    private static func recordingKey(_ title: String, artists: String) -> String {
        // Require corroborating artist metadata for ambiguous qualifiers like "(with strings)".
        let pattern = #"(?i)[(\[]\s*with\s+([^()\[\]]+)[)\]]"#
        if let range = title.range(of: pattern, options: .regularExpression) {
            let guest = String(title[range].dropFirst().dropLast()).trimmingCharacters(in: .whitespaces)
            let name = String(guest.dropFirst(4)).trimmingCharacters(in: .whitespaces)
            if !LyricsMatch.key(artists).contains(LyricsMatch.key(name)) { return LyricsMatch.key(title) }
        }
        return LyricsMatch.key(searchTitle(title))
    }

    static func identifiers(in data: Data, query: LyricsSearchQuery) throws -> [String] {
        guard let response = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let hits = response["hits"] as? [Any] else { throw CocoaError(.propertyListReadCorrupt) }
        return hits.compactMap { entry in
            guard let hit = entry as? [String: Any], let id = hit["isrc"] as? String,
                  let title = hit["title"] as? String, let artist = hit["artist"] as? String,
                  ([query.title] + query.titleVariants).contains(where: {
                      recordingKey($0, artists: artist) == recordingKey(title, artists: artist)
                  }),
                  query.allArtistNames.contains(where: { LyricsMatch.sameArtist(artist, $0) }) else { return nil }
            let duration = (hit["duration"] as? NSNumber)?.doubleValue
                ?? (hit["duration"] as? String).flatMap(Double.init)
            let ms = duration.flatMap { (0...86_400).contains($0) ? Int(($0 * 1000).rounded()) : nil }
            return LyricsMatch.lengthMatches(ms, query.durationMs, slackMs: 4500) ? id : nil
        }
    }
}
