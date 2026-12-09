import Foundation

struct LrcRedLyricsRepository: LyricsRepository {
    func getLyrics(_ query: LyricsSearchQuery, options: LyricsOptions) throws -> LyricsDto {
        var tried = Set<String>()
        func lookup(_ isrc: String) throws -> LyricsDto? {
            try LyricsRequestBudget.check()
            let key = isrc.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            guard tried.insert(key).inserted else { return nil }
            return try getLyrics(isrc: key)
        }
        if let isrc = query.isrc, let result = try lookup(isrc) { return result }
        let titles = [query.title] + query.titleVariants
        guard let artist = query.allArtistNames.first else { throw LyricsError.noSuchSong }
        var searched = Set<String>()
        for title in titles {
            let key = LyricsMatch.key(title)
            guard !key.isEmpty, searched.insert(key).inserted else { continue }
            try LyricsRequestBudget.check()
            var components = URLComponents()
            components.scheme = "https"
            components.host = "lrc.red"
            for path in ["/search.json", "/match.json"] {
                try LyricsRequestBudget.check()
                components.path = path
                components.queryItems = path == "/search.json"
                    ? [URLQueryItem(name: "q", value: title + " " + artist)]
                    : [URLQueryItem(name: "track", value: title), URLQueryItem(name: "artist", value: artist)]
                components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
                guard let url = components.url,
                      let data = try? LyricsSourceHTTP.getData(url, tag: "lrc.red"),
                      let ids = try? LrcRedMatches.identifiers(in: data, query: query) else { continue }
                for id in ids {
                    if let result = try lookup(id) { return result }
                }
            }
        }
        try LyricsRequestBudget.check()
        throw LyricsError.noSuchSong
    }

    private func getLyrics(isrc: String) throws -> LyricsDto? {
        let identifier = isrc.uppercased()
        guard identifier.range(of: #"^[A-Z]{2}[A-Z0-9]{3}[0-9]{7}$"#, options: .regularExpression) != nil,
              let url = URL(string: "https://lrc.red/s/\(identifier).ttml") else { return nil }
        guard let file = LyricsSourceHTTP.getText(url, headers: ["Accept": "application/ttml+xml"], tag: "lrc.red") else {
            try LyricsRequestBudget.check()
            return nil
        }
        guard let parsed = try? AmllTtmlParser.parse(file) else { return nil }
        var dto = AmllLyricsMapper.makeDto(parsed, logTag: "lrc.red")
        guard !dto.lines.isEmpty else { return nil }
        dto.providerName = "lrc.red"
        dto.providerURL = URL(string: "https://lrc.red/")
        return dto
    }
}
