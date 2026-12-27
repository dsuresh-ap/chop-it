import UIKit

/// What the child has made so far. It travels from station to station, so the
/// dish that gets eaten is the one the child built.
///
/// Field      | written by                         | read by
/// -----------|------------------------------------|---------------------------------
/// chosen     | Choose                             | Wash, Chop, Stir, Top, Blend, Stack, DishNode
/// toppings   | Top                                | DishNode (Bake, Serve)
/// isBaked    | Bake                               | DishNode (Serve)
/// peeled     | Peel                               | Chop
/// hasSyrup   | Cover                              | DishNode (Top, Serve)
/// hasCheese  | Cover                              | DishNode (Bake, Serve)
final class MealState {
    struct Topping {
        var food: Food
        /// Position on the dish, where the dish's edge is at distance 1 from the centre.
        var position: CGPoint
        var rotation: CGFloat
    }

    let recipe: Recipe
    /// Fixed when the meal starts, so changing the setting never changes a meal half way.
    let level: Difficulty
    var chosen: [Food] = []
    var toppings: [Topping] = []
    var isBaked = false
    var peeled: Set<Food> = []
    var hasSyrup = false
    var hasCheese = false

    init(recipe: Recipe, level: Difficulty = .easy) {
        self.recipe = recipe
        self.level = level
    }

    var steps: [Step] { recipe.steps(level) }

    var mixColor: UIColor { .blend(chosen.map(\.color)) }
}
