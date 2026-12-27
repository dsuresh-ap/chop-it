import SpriteKit

enum Station {
    static func make(_ step: Step, context: StationContext) -> StationNode {
        switch step {
        case let .choose(foods, count):
            let station = ChooseStation(context: context)
            station.foods = foods
            station.count = count
            return station
        case .wash: return WashStation(context: context)
        case .peel: return PeelStation(context: context)
        case .chop: return ChopStation(context: context)
        case let .measure(things):
            let station = MeasureStation(context: context)
            station.things = things
            return station
        case .simmer: return SimmerStation(context: context)
        case .season: return SeasonStation(context: context)
        case .syrup, .grate:
            let station = CoverStation(context: context)
            station.topping = step == .syrup ? .syrup : .cheese
            return station
        case .rush: return RushStation(context: context)
        case let .stir(vessel):
            let station = StirStation(context: context)
            station.vessel = vessel
            return station
        case let .crack(eggs):
            let station = CrackStation(context: context)
            station.eggs = eggs
            return station
        case .roll: return RollStation(context: context)
        case let .top(options):
            let station = TopStation(context: context)
            station.options = options ?? context.meal.chosen
            return station
        case .bake: return BakeStation(context: context)
        case let .flip(count):
            let station = FlipStation(context: context)
            station.count = count
            return station
        case .blend: return BlendStation(context: context)
        case .stack: return StackStation(context: context)
        case .serve: return ServeStation(context: context)
        }
    }

    /// False when there is nothing to do, such as peeling a mushroom.
    static func isNeeded(_ step: Step, for meal: MealState) -> Bool {
        step != .peel || meal.chosen.contains { $0.flesh != nil }
    }

    #if DEBUG
    /// Fills in what earlier steps would have made, when a launch argument skips them.
    static func pretendEarlierSteps(_ meal: MealState, before index: Int) {
        for step in meal.steps.prefix(index) {
            switch step {
            case let .choose(foods, count): meal.chosen = Array(foods.prefix(count))
            case .bake: meal.isBaked = true
            case .peel: meal.peeled = Set(meal.chosen.filter { $0.flesh != nil })
            case .syrup: meal.hasSyrup = true
            case .grate: meal.hasCheese = true
            case let .top(options):
                let foods = options ?? meal.chosen
                meal.toppings = (0..<6).map { i in
                    let angle = CGFloat(i) * 1.05
                    return .init(food: foods[i % foods.count],
                                 position: CGPoint(x: cos(angle) * 0.65, y: sin(angle) * 0.65), rotation: angle)
                }
            default: break
            }
        }
    }
    #endif
}
