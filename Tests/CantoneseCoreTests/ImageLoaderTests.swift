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

    @Test("all six scenario images are bundled and loadable")
    func scenarioImages() {
        for name in ["cafe", "metro", "tickets", "directions", "shop", "cinema"] {
            #expect(ImageLoader.hasImage(named: name), "missing scenario image \(name)")
            let image = ImageLoader.image(named: name)
            #expect(image != nil)
            #expect(image?.size.width ?? 0 > 0)
        }
    }

    @Test("all 400 word images are bundled and loadable")
    func wordImages() {
        let words = ContentLoader.loadWords()
        #expect(words.count == 400)
        let missing = words.filter { !ImageLoader.hasImage(named: $0.id) }.map(\.id)
        #expect(missing.isEmpty, "missing word images: \(missing.prefix(10))")
    }
}
