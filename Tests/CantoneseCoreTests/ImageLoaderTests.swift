import Foundation
import Testing
@testable import CantoneseCore

@Suite("ImageLoaderTests")
struct ImageLoaderTests {
    @Test("missing image returns nil without crashing")
    func missingImage() {
        #expect(ImageLoader.image(named: "definitely-not-an-image-xyz") == nil)
        #expect(!ImageLoader.hasImage(named: "definitely-not-an-image-xyz"))
    }

    @Test("scenario image names resolve or fall back cleanly")
    func scenarioImageNames() {
        // Whether or not images are bundled yet, lookup must be safe and
        // return a consistent result between the two helpers.
        for name in ["cafe", "metro", "tickets", "directions", "shop", "cinema"] {
            #expect(ImageLoader.hasImage(named: name) == (ImageLoader.image(named: name) != nil))
        }
    }
}
