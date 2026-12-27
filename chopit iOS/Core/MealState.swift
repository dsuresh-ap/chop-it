import UIKit

/// What the child has made so far. It travels from station to station, so the
/// dish that gets eaten is the one the child built.
///
/// Field      | written by                         | read by
/// -----------|------------------------------------|---------------------------------
/// chosen     | Choose                             | Wash, Chop, Stir, Top, Blend, Stack, DishNode
/// toppings   | Top                                | DishNode (Bake, Serve)
/// isBaked    | Bake                               | DishNode (Serve)
final class MealState {
    struct Topping {
        var food: Food
        /// Position on the dish, where the dish's edge is at distance 1 from the centre.
        var position: CGPoint
        var rotation: CGFloat
    }

    let recipe: Recipe
    var chosen: [Food] = []
    var toppings: [Topping] = []
    var isBaked = false

    init(recipe: Recipe) { self.recipe = recipe }

    var mixColor: UIColor { .blend(chosen.map(\.color)) }
}
