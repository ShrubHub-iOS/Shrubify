import Foundation

struct LrcRedLyricsRepository: LyricsRepository {
    private let client = "Shrubify/\(EeveeSpotify.version) (+https://github.com/ShrubHub-iOS/Shrubify/issues)"

    func getLyrics(_ query: LyricsSearchQuery, options: LyricsOptions) throws -> LyricsDto {
        var tried = Set<String>()
        func lookup(_ isrc: String) throws -> LyricsDto? {
            try LyricsRequestBudget.check()
            let key = isrc.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            guard tried.insert(key).inserted else { return nil }
            return try getLyrics(isrc: key)
        }
        if let isrc = query.isrc, let result = try lookup(isrc) { return result }
        let titles = ([query.title] + query.titleVariants).flatMap { [LrcRedMatches.searchTitle($0), $0] }
        guard let artist = query.allArtistNames.first else { throw LyricsError.noSuchSong }
        var searched = Set<String>()
        for title in titles {
            let key = LyricsMatch.key(title)
            guard !key.isEmpty, searched.insert(key).inserted else { continue }
            try LyricsRequestBudget.check()
            var components = URLComponents()
            components.scheme = "https"
            components.host = "lrc.red"
            components.path = "/search.json"
            for term in [title + " " + artist, title] {
                try LyricsRequestBudget.check()
                components.queryItems = [URLQueryItem(name: "q", value: term)]
                components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
                guard let url = components.url else { continue }
                let data = try LyricsSourceHTTP.getData(url, tag: "lrc.red", userAgent: client)
                let ids = try LrcRedMatches.identifiers(in: data, query: query)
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
        let base = url.deletingPathExtension()
        var dto: LyricsDto
        if let file = LyricsSourceHTTP.getText(url, headers: ["User-Agent": client, "Accept": "application/ttml+xml"], tag: "lrc.red"),
           let parsed = try? AmllTtmlParser.parse(file) {
            dto = AmllLyricsMapper.makeDto(parsed, logTag: "lrc.red")
        } else {
            try LyricsRequestBudget.check()
            guard let file = LyricsSourceHTTP.getText(base.appendingPathExtension("lrc"),
                                                       headers: ["User-Agent": client], tag: "lrc.red") else { return nil }
            let lines = LrcRedTimedText.parse(file)
            dto = LyricsDto(lines: lines, timeSynced: true,
                            romanization: lines.map(\.content).canBeRomanized ? .canBeRomanized : .original)
        }
        guard !dto.lines.isEmpty else { return nil }
        dto.providerName = "lrc.red"
        dto.providerURL = base
        return dto
    }
}
