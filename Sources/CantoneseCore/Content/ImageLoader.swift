import Foundation
import AppKit

/// Loads bundled images from SwiftPM's `Bundle.module`.
///
/// SwiftPM `.process("Resources")` places images inside the module bundle,
/// NOT the main bundle, so `NSImage(named:)` cannot find them. Use this helper
/// instead. Missing images return nil so callers can show a placeholder.
public enum ImageLoader {
    /// Loads an image by name from the `Images` subdirectory of the module
    /// bundle, trying common extensions. `name` should omit the extension.
    public static func image(named name: String) -> NSImage? {
        for ext in ["png", "jpg", "jpeg", "webp", "heic", "tiff"] {
            if let url = Bundle.module.url(forResource: name, withExtension: ext, subdirectory: "Images"),
               let image = NSImage(contentsOf: url) {
                return image
            }
        }
        // Also try the bundle root (no subdirectory) for convenience.
        for ext in ["png", "jpg", "jpeg", "webp", "heic", "tiff"] {
            if let url = Bundle.module.url(forResource: name, withExtension: ext),
               let image = NSImage(contentsOf: url) {
                return image
            }
        }
        return nil
    }

    /// Whether an image exists for the given name.
    public static func hasImage(named name: String) -> Bool {
        image(named: name) != nil
    }
}
