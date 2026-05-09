import Foundation

// MARK: - NetworkError

enum NetworkError: LocalizedError {
    case invalidURL
    case noData
    case decodingFailed(Error)
    case serverError(Int)
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:           return "Invalid URL."
        case .noData:               return "No data received from server."
        case .decodingFailed:       return "Failed to parse server response."
        case .serverError(let code): return "Server error (code \(code))."
        case .unknown(let e):       return e.localizedDescription
        }
    }
}

// MARK: - Endpoint (type-safe URL construction)

enum Endpoint {
    private static let baseURL  = "https://api.themoviedb.org/3"
    private static let apiKey   = "YOUR_TMDB_API_KEY" // Replace with your key

    case popularMovies(page: Int)
    case searchMovies(query: String, page: Int)
    case movieDetail(id: Int)

    var url: URL? {
        var components = URLComponents(string: Endpoint.baseURL + path)
        components?.queryItems = queryItems + [URLQueryItem(name: "api_key", value: Endpoint.apiKey)]
        return components?.url
    }

    private var path: String {
        switch self {
        case .popularMovies:       return "/movie/popular"
        case .searchMovies:        return "/search/movie"
        case .movieDetail(let id): return "/movie/\(id)"
        }
    }

    private var queryItems: [URLQueryItem] {
        switch self {
        case .popularMovies(let page):
            return [URLQueryItem(name: "page", value: "\(page)")]
        case .searchMovies(let query, let page):
            return [
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "page",  value: "\(page)")
            ]
        case .movieDetail:
            return []
        }
    }
}

// MARK: - NetworkServiceProtocol

protocol NetworkServiceProtocol {
    func fetch<T: Decodable>(_ type: T.Type, from endpoint: Endpoint) async throws -> T
}

// MARK: - NetworkService

final class NetworkService: NetworkServiceProtocol {

    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    func fetch<T: Decodable>(_ type: T.Type, from endpoint: Endpoint) async throws -> T {
        guard let url = endpoint.url else { throw NetworkError.invalidURL }

        let (data, response) = try await session.data(from: url)

        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw NetworkError.serverError(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingFailed(error)
        }
    }
}
