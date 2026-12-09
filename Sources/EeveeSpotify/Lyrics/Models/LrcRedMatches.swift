import Foundation

enum LrcRedMatches {
    static func identifiers(in data: Data, query: LyricsSearchQuery) throws -> [String] {
        guard let response = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let hits = response["hits"] as? [Any] else { throw CocoaError(.propertyListReadCorrupt) }
        func recordingTitle(_ title: String) -> String {
            // Featured credits vary by catalog. Keep live, remix and acoustic qualifiers.
            LyricsMatch.key(title.replacingOccurrences(of: #"(?i)\s*[(\[]\s*(?:feat\.?|ft\.?|featuring)\s+[^)\]]+[)\]]"#,
                                                       with: "", options: .regularExpression))
        }
        let titles = Set(([query.title] + query.titleVariants).map(recordingTitle).filter { !$0.isEmpty })
        return hits.compactMap { entry in
            guard let hit = entry as? [String: Any], let id = hit["isrc"] as? String,
                  let title = hit["title"] as? String, let artist = hit["artist"] as? String,
                  titles.contains(recordingTitle(title)),
                  query.allArtistNames.contains(where: { LyricsMatch.sameArtist(artist, $0) }) else { return nil }
            let duration = (hit["duration"] as? NSNumber)?.doubleValue
                ?? (hit["duration"] as? String).flatMap(Double.init)
            let ms = duration.flatMap { (0...86_400).contains($0) ? Int(($0 * 1000).rounded()) : nil }
            return LyricsMatch.lengthMatches(ms, query.durationMs, slackMs: 4500) ? id : nil
        }
    }
}
