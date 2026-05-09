import XCTest
@testable import MovieBrowser

// MARK: - MockNetworkService

final class MockNetworkService: NetworkServiceProtocol {
    var result: Result<MovieResponse, NetworkError>

    init(result: Result<MovieResponse, NetworkError>) {
        self.result = result
    }

    func fetch<T: Decodable>(_ type: T.Type, from endpoint: Endpoint) async throws -> T {
        switch result {
        case .success(let response):
            guard let typed = response as? T else { throw NetworkError.decodingFailed(NSError()) }
            return typed
        case .failure(let error):
            throw error
        }
    }
}

// MARK: - MovieListViewModelTests

@MainActor
final class MovieListViewModelTests: XCTestCase {

    func test_loadMovies_success_populatesMovies() async {
        let mockResponse = MovieResponse(page: 1, results: Movie.fixtures, totalPages: 5, totalResults: 100)
        let mock = MockNetworkService(result: .success(mockResponse))
        let vm   = MovieListViewModel(networkService: mock)

        await vm.loadMovies()

        XCTAssertEqual(vm.movies.count, 3)
        XCTAssertEqual(vm.movies.first?.title, "Inception")
        XCTAssertNil(vm.errorMessage)
        XCTAssertFalse(vm.isLoading)
    }

    func test_loadMovies_failure_setsErrorMessage() async {
        let mock = MockNetworkService(result: .failure(.serverError(500)))
        let vm   = MovieListViewModel(networkService: mock)

        await vm.loadMovies()

        XCTAssertTrue(vm.movies.isEmpty)
        XCTAssertNotNil(vm.errorMessage)
        XCTAssertFalse(vm.isLoading)
    }

    func test_loadMovies_emptyResults() async {
        let mockResponse = MovieResponse(page: 1, results: [], totalPages: 1, totalResults: 0)
        let mock = MockNetworkService(result: .success(mockResponse))
        let vm   = MovieListViewModel(networkService: mock)

        await vm.loadMovies()

        XCTAssertTrue(vm.movies.isEmpty)
        XCTAssertNil(vm.errorMessage)
    }

    func test_hasMorePages_whenOnLastPage() async {
        let mockResponse = MovieResponse(page: 1, results: Movie.fixtures, totalPages: 1, totalResults: 3)
        let mock = MockNetworkService(result: .success(mockResponse))
        let vm   = MovieListViewModel(networkService: mock)

        await vm.loadMovies()

        XCTAssertFalse(vm.hasMorePages)
    }

    func test_refresh_resetsMovies() async {
        let mockResponse = MovieResponse(page: 1, results: Movie.fixtures, totalPages: 2, totalResults: 6)
        let mock = MockNetworkService(result: .success(mockResponse))
        let vm   = MovieListViewModel(networkService: mock)

        await vm.loadMovies()
        XCTAssertEqual(vm.movies.count, 3)

        await vm.refresh()
        XCTAssertEqual(vm.movies.count, 3) // reloads from page 1
    }
}
