import SpriteKit
import Testing
@testable import chopit

@MainActor
struct KitchenTests {
    @Test(arguments: Recipe.allCases)
    func everyMealEndsByServing(_ recipe: Recipe) {
        for level in Difficulty.allCases {
            #expect(recipe.steps(level).last == .serve)
            #expect(recipe.steps(level).filter { $0 == .serve }.count == 1)
        }
    }

    @Test(arguments: Recipe.allCases)
    func choicesFitTheScreenAndLeaveARealChoice(_ recipe: Recipe) {
        for case let .choose(foods, count) in recipe.steps(.easy) {
            #expect(foods.count <= 6)
            #expect(foods.count > count)
            #expect(Set(foods).count == foods.count)
        }
    }

    @Test func stripsCoverTheWholeFood() {
        let strips = Slicing.strips(cuts: [0.72, 0.28, 0.5])
        #expect(strips.count == 4)
        #expect(strips.first?.minX == 0)
        #expect(strips.last?.maxX == 1)
        #expect(abs(strips.reduce(0) { $0 + $1.width } - 1) < 0.0001)
    }

    @Test func slicingASliceStaysInsideIt() {
        let whole = Art.texture(Food.carrot.wholeArt, width: 200)
        #expect(whole.textureRect() == CGRect(x: 0, y: 0, width: 1, height: 1))
        let half = Slicing.texture(CGRect(x: 0.5, y: 0, width: 0.5, height: 1), of: whole)
        let quarter = Slicing.texture(CGRect(x: 0.5, y: 0, width: 0.5, height: 1), of: half)
        #expect(abs(quarter.textureRect().minX - 0.75) < 0.01)
    }

    @Test func settingsRememberAndDefaultToGentle() throws {
        let store = try #require(UserDefaults(suiteName: "KitchenTests"))
        store.removePersistentDomain(forName: "KitchenTests")
        let settings = Settings(store: store)
        #expect(settings.music && settings.sounds && !settings.words)
        #expect(settings.sleepMinutes == 0)
        #expect(settings.difficulty == .easy)
        settings.difficulty = .hard
        #expect(Settings(store: store).difficulty == .hard)
        settings.music = false
        #expect(!Settings(store: store).music)
    }

    /// iPad 13-inch, iPad mini upright, iPhone Pro Max, iPhone Pro, and the inner screen of iPhone Duo.
    @Test(arguments: [(1376, 1032, 0), (744, 1133, 0), (956, 440, 62), (874, 402, 62), (951, 669, 0)] as [(CGFloat, CGFloat, CGFloat)])
    func playAreaStaysInTheMiddle(_ width: CGFloat, _ height: CGFloat, _ inset: CGFloat) {
        let fit = KitchenScene.fit(in: CGSize(width: width, height: height), leftInset: inset)
        #expect(fit.shift == 0)
        #expect(abs(fit.scale - min(width / 1024, height / 768)) < 0.0001)
    }

    /// The outer screen of iPhone Duo: the play area keeps clear of the camera, and still fits.
    @Test func playAreaLeavesRoomForTheCamera() {
        let fit = KitchenScene.fit(in: CGSize(width: 678, height: 466), leftInset: 84)
        let left = 678 / 2 + fit.shift - 512 * fit.scale
        #expect(abs(left - 84) < 0.01)
        #expect(left + 1024 * fit.scale < 678.01)
        #expect(768 * fit.scale <= 466)
        #expect(150 * fit.scale >= 78)      // the smallest touch target, calm rule 7
    }

    @Test func everySoundIsInTheApp() {
        for sound in Sound.allCases {
            #expect(Bundle.main.url(forResource: "sfx_\(sound.rawValue)", withExtension: "m4a") != nil, "\(sound)")
        }
        #expect(Bundle.main.url(forResource: "music_kitchen", withExtension: "m4a") != nil)
    }

    @Test func everyPictureIsInTheApp() {
        let names = Food.allCases.flatMap { [$0.wholeArt, $0.pieceArt] } + Recipe.allCases.map(\.cardArt) + Self.otherArt
        for name in names { #expect(Art.exists(name), "\(name)") }
    }

    /// Keep in step with docs/ART.md.
    static let otherArt = [
        "tool_hand", "tool_home", "tool_board", "tool_knife", "tool_basket", "tool_tap", "tool_mud", "tool_spoon",
        "tool_pot", "tool_mixbowl", "tool_egg", "tool_egg_cracked", "tool_eggshell", "tool_yolk", "tool_rollingpin", "tool_dough",
        "tool_oven", "tool_pan", "tool_blender", "tool_spatula", "tool_jug", "tool_radio", "tool_parents", "tool_moon", "tool_hat",
        "tool_syrup", "tool_peeler", "tool_grater", "tool_measure", "tool_milk", "tool_flour", "tool_salt", "tool_herbs",
        "tool_bell", "tool_flame", "dish_syrup",
        "dish_bowl", "dish_plate", "dish_glass", "dish_pizza_raw", "dish_pizza_baked", "dish_pancakes",
        "dish_pancake_raw", "dish_pancake_cooked", "dish_bread_bottom", "dish_bread_top",
        "guest_bear_body", "guest_bear_happy", "guest_bear_open", "guest_bear_blink", "guest_bear_asleep",
        "guest_bunny_body", "guest_bunny_happy", "guest_bunny_open", "guest_bunny_blink",
        "guest_cat_body", "guest_cat_happy", "guest_cat_open", "guest_cat_blink",
    ]
}
