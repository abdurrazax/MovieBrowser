import Foundation

// MARK: - Movie

struct Movie: Identifiable, Codable, Equatable {
    let id: Int
    let title: String
    let overview: String
    let releaseDate: String
    let voteAverage: Double
    let posterPath: String?
    let backdropPath: String?

    var posterURL: URL? {
        guard let path = posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(path)")
    }

    var backdropURL: URL? {
        guard let path = backdropPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w780\(path)")
    }

    var formattedRating: String {
        String(format: "%.1f", voteAverage)
    }

    var formattedYear: String {
        String(releaseDate.prefix(4))
    }
}

// MARK: - MovieResponse (API pagination wrapper)

struct MovieResponse: Codable {
    let page: Int
    let results: [Movie]
    let totalPages: Int
    let totalResults: Int
}

// MARK: - Test Fixtures

#if DEBUG
extension Movie {
    static var fixtures: [Movie] {
        [
            Movie(id: 1, title: "Inception", overview: "A thief who steals corporate secrets.", releaseDate: "2010-07-16", voteAverage: 8.4, posterPath: nil, backdropPath: nil),
            Movie(id: 2, title: "The Dark Knight", overview: "Batman raises the stakes in his war on crime.", releaseDate: "2008-07-18", voteAverage: 9.0, posterPath: nil, backdropPath: nil),
            Movie(id: 3, title: "Interstellar", overview: "A team of explorers travel through a wormhole.", releaseDate: "2014-11-07", voteAverage: 8.6, posterPath: nil, backdropPath: nil),
        ]
    }
}
#endif
