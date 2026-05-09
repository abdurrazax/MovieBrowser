import Foundation
import Combine

// MARK: - MovieListViewModel

@MainActor
final class MovieListViewModel: ObservableObject {

    // MARK: - Published State

    @Published private(set) var movies: [Movie] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var hasMorePages: Bool = true
    @Published var searchQuery: String = ""

    // MARK: - Private State

    private var currentPage = 1
    private var totalPages  = 1
    private var isSearching: Bool { !searchQuery.trimmingCharacters(in: .whitespaces).isEmpty }

    // MARK: - Dependencies

    private let networkService: NetworkServiceProtocol
    private let debouncer = Debouncer(delay: 0.4)
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init

    init(networkService: NetworkServiceProtocol = NetworkService()) {
        self.networkService = networkService
        bindSearch()
    }

    // MARK: - Public Intent

    func loadMovies() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        do {
            let endpoint = Endpoint.popularMovies(page: currentPage)
            let response = try await networkService.fetch(MovieResponse.self, from: endpoint)
            movies      = response.results
            totalPages  = response.totalPages
            hasMorePages = currentPage < totalPages
        } catch {
            errorMessage = (error as? NetworkError)?.errorDescription ?? error.localizedDescription
        }
        isLoading = false
    }

    func loadNextPage() async {
        guard !isLoading, hasMorePages else { return }
        currentPage += 1
        isLoading = true
        do {
            let endpoint = isSearching
                ? Endpoint.searchMovies(query: searchQuery, page: currentPage)
                : Endpoint.popularMovies(page: currentPage)
            let response = try await networkService.fetch(MovieResponse.self, from: endpoint)
            movies      += response.results
            totalPages   = response.totalPages
            hasMorePages = currentPage < totalPages
        } catch {
            currentPage -= 1
            errorMessage = (error as? NetworkError)?.errorDescription ?? error.localizedDescription
        }
        isLoading = false
    }

    func refresh() async {
        currentPage  = 1
        hasMorePages = true
        movies       = []
        await loadMovies()
    }

    // MARK: - Search Binding

    private func bindSearch() {
        $searchQuery
            .dropFirst()
            .sink { [weak self] query in
                self?.debouncer.run {
                    Task { await self?.performSearch(query: query) }
                }
            }
            .store(in: &cancellables)
    }

    private func performSearch(query: String) async {
        currentPage  = 1
        hasMorePages = true
        movies       = []
        if query.trimmingCharacters(in: .whitespaces).isEmpty {
            await loadMovies()
        } else {
            isLoading = true
            do {
                let response = try await networkService.fetch(
                    MovieResponse.self,
                    from: .searchMovies(query: query, page: 1)
                )
                movies       = response.results
                totalPages   = response.totalPages
                hasMorePages = currentPage < totalPages
            } catch {
                errorMessage = (error as? NetworkError)?.errorDescription ?? error.localizedDescription
            }
            isLoading = false
        }
    }
}
