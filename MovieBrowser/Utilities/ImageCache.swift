import UIKit

// MARK: - ImageCache

final class ImageCache {
    static let shared = ImageCache()
    private let cache = NSCache<NSString, UIImage>()
    private init() {
        cache.countLimit    = 100   // max 100 images
        cache.totalCostLimit = 50 * 1024 * 1024 // 50 MB
    }

    func image(for url: URL) -> UIImage? {
        cache.object(forKey: url.absoluteString as NSString)
    }

    func store(_ image: UIImage, for url: URL) {
        let cost = Int(image.size.width * image.size.height * image.scale)
        cache.setObject(image, forKey: url.absoluteString as NSString, cost: cost)
    }
}

// MARK: - UIImageView Async Loading

extension UIImageView {
    private static var taskKey = "imageLoadTask"

    @discardableResult
    func loadImage(from url: URL, placeholder: UIImage? = nil) -> Task<Void, Never> {
        image = placeholder

        if let cached = ImageCache.shared.image(for: url) {
            image = cached
            return Task {}
        }

        let task = Task { @MainActor in
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                guard !Task.isCancelled, let img = UIImage(data: data) else { return }
                ImageCache.shared.store(img, for: url)
                self.image = img
            } catch {
                // Keep placeholder on error
            }
        }
        return task
    }
}

// MARK: - Debouncer

final class Debouncer {
    private let delay: TimeInterval
    private var workItem: DispatchWorkItem?

    init(delay: TimeInterval) {
        self.delay = delay
    }

    func run(action: @escaping () -> Void) {
        workItem?.cancel()
        let item = DispatchWorkItem(block: action)
        workItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }
}
