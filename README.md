# MovieBrowser 🎬

A native iOS app demonstrating **production-level REST API integration** using Swift, UIKit, and async/await — built with MVVM + Clean Architecture and zero third-party dependencies.

> Portfolio project showcasing modern Swift networking, image caching, and testable architecture.

---

## 📱 Features

- Browse popular movies from a REST API
- Search movies by title with debounced input
- View movie details (poster, rating, overview, release date)
- Image caching with `NSCache` — no redundant network calls
- Graceful error handling with user-friendly messages
- Full offline state handling

---

## 🏗 Architecture

```
MovieBrowser/
├── Models/
│   ├── Movie.swift               # Codable domain model
│   └── MovieResponse.swift       # API response wrapper
├── Networking/
│   ├── NetworkService.swift      # Protocol + URLSession implementation
│   ├── Endpoint.swift            # Type-safe URL construction
│   └── NetworkError.swift        # Typed error enum
├── ViewModels/
│   ├── MovieListViewModel.swift  # List logic + search + pagination
│   └── MovieDetailViewModel.swift
├── Views/
│   ├── MovieListViewController.swift
│   ├── MovieDetailViewController.swift
│   └── MovieCell.swift
└── Utilities/
    ├── ImageCache.swift          # NSCache-based image caching
    └── Debouncer.swift           # Search debounce utility
```

**Key pattern:** `NetworkService` is injected via protocol — ViewModels never touch `URLSession` directly, making them fully unit-testable with mock services.

---

## 🛠 Tech Stack

| Area | Technology |
|------|-----------|
| Language | Swift 5.9 |
| UI | UIKit (programmatic, no storyboards) |
| Networking | URLSession + async/await |
| Architecture | MVVM + Clean Architecture |
| Caching | NSCache (image) |
| Testing | XCTest with mock NetworkService |
| Min iOS | iOS 15+ |
| Dependencies | **None** — pure Apple frameworks |

---

## 🧪 Testing Approach

```swift
// ViewModels are tested with a MockNetworkService
let mock = MockNetworkService(result: .success(Movie.fixtures))
let vm   = MovieListViewModel(networkService: mock)
await vm.loadMovies()
XCTAssertEqual(vm.movies.count, 3)
```

Unit tests cover: successful fetch, empty results, network errors, and search filtering.

---

## 🚀 Getting Started

1. Clone the repo: `git clone https://github.com/abdurrazaq-dev/MovieBrowser.git`
2. Open `MovieBrowser.xcodeproj` in Xcode 15+
3. Add your [TMDB API key](https://www.themoviedb.org/settings/api) in `Endpoint.swift`
4. Build and run

---

## 💡 Key Design Decisions

- **Type-safe endpoints** — `Endpoint` enum makes URL construction safe and testable, eliminating stringly-typed URL bugs
- **Protocol-based networking** — swap real/mock service with one line in tests
- **Debounced search** — custom `Debouncer` prevents API spam on every keystroke
- **NSCache image caching** — images load once and persist in memory; cell reuse handled correctly

---

## 👨‍💻 Author

**Abdur Razaq** — Senior iOS Developer  
[LinkedIn](https://linkedin.com) · [GitHub](https://github.com/abdurrazaq-dev)
