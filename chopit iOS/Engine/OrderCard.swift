import SpriteKit

/// A friend standing behind a card that shows, in pictures, what they would like. Used on medium and hard.
/// The origin is the middle of the card. On hard the pictures go away after a while; `peek()` brings them back.
final class OrderCard: SKNode {
    let size: CGSize
    private let pieces: [SKNode]
    private let hasFriend: Bool
    private let pictures = SKNode()
    /// Shown in place of the pictures: the friend is waiting for you to remember.
    private let dots = SKNode()
    private let shownFor: TimeInterval?

    enum Entry {
        case picture(String)
        /// A free place: the child decides.
        case anything
        /// Crossed out: the friend must not have this.
        case never(String)
    }

    convenience init(_ foods: [Food], columns: Int, guest: String, shownFor: TimeInterval?, cell: CGFloat = 82) {
        self.init(foods.map { .picture($0.pieceArt) }, label: "Friend would like " + foods.map(\.word).joined(separator: ", "),
                  columns: columns, guest: guest, shownFor: shownFor, cell: cell)
    }

    init(_ entries: [Entry], label: String, columns: Int, guest: String?, shownFor: TimeInterval?, cell: CGFloat = 82) {
        let rows = (entries.count + columns - 1) / columns
        size = CGSize(width: CGFloat(columns) * cell + 24, height: CGFloat(rows) * cell + 24)
        pieces = entries.map { Self.node(for: $0, cell: cell) }
        hasFriend = guest != nil
        self.shownFor = shownFor
        super.init()
        makeAccessible(label)

        if let guest {
            let friend = GuestNode(guest, width: 104)
            friend.position.y = size.height / 2 - 14
            addChild(friend)
        }

        let card = SKShapeNode(rectOf: size, cornerRadius: 26)
        card.fillColor = Palette.cream
        card.strokeColor = Palette.counterEdge
        card.lineWidth = 6
        card.zPosition = 1
        addChild(card)

        for (i, piece) in pieces.enumerated() {
            piece.position = CGPoint(x: (CGFloat(i % columns) - CGFloat(columns - 1) / 2) * cell,
                                     y: (CGFloat(rows - 1) / 2 - CGFloat(i / columns)) * cell)
            pictures.addChild(piece)
        }
        pictures.zPosition = 2
        addChild(pictures)

        for i in -1...1 {
            let dot = SKShapeNode(circleOfRadius: 9)
            dot.fillColor = Palette.counterEdge
            dot.strokeColor = .clear
            dot.position.x = CGFloat(i) * 32
            dots.addChild(dot)
        }
        dots.zPosition = 2
        dots.alpha = 0
        addChild(dots)
        peek()
    }

    required init?(coder: NSCoder) { fatalError("Created in code") }

    private static func node(for entry: Entry, cell: CGFloat) -> SKNode {
        switch entry {
        case let .picture(art):
            return picture(art, cell: cell)
        case .anything:
            let ring = CGPath(ellipseIn: CGRect(x: -cell * 0.34, y: -cell * 0.34, width: cell * 0.68, height: cell * 0.68), transform: nil)
            let place = SKShapeNode(path: ring.copy(dashingWithPhase: 0, lengths: [9, 8]))
            place.strokeColor = Palette.counterEdge
            place.lineWidth = 5
            place.lineCap = .round
            return place
        case let .never(art):
            let node = SKNode()
            let food = picture(art, cell: cell)
            food.alpha = 0.6
            node.addChild(food)
            let cross = CGMutablePath(), r = cell * 0.42
            cross.addEllipse(in: CGRect(x: -r, y: -r, width: r * 2, height: r * 2))
            cross.move(to: CGPoint(x: -r * 0.7, y: r * 0.7))
            cross.addLine(to: CGPoint(x: r * 0.7, y: -r * 0.7))
            let sign = SKShapeNode(path: cross)
            sign.strokeColor = Palette.tomato
            sign.lineWidth = 7
            sign.zPosition = 1
            node.addChild(sign)
            return node
        }
    }

    /// Fits tall pictures, such as shakers, into the cell too.
    private static func picture(_ art: String, cell: CGFloat) -> SKNode {
        let sprite = Art.sprite(art, width: cell * 0.88)
        let tooTall = sprite.size.height / (cell * 0.92)
        if tooTall > 1 { sprite.size = CGSize(width: sprite.size.width / tooTall, height: sprite.size.height / tooTall) }
        return sprite
    }

    func contains(tap point: CGPoint) -> Bool {
        let place = point - position
        return abs(place.x) < size.width / 2 + 20 && place.y > -size.height / 2 - 20 && place.y < size.height / 2 + (hasFriend ? 110 : 20)
    }

    /// Shows the pictures, and hides them again if they are meant to be remembered.
    func peek() {
        pictures.run(.fadeAlpha(to: 1, duration: 0.3), withKey: "show")
        dots.run(.fadeAlpha(to: 0, duration: 0.3), withKey: "show")
        guard let shownFor else { return }
        run(.sequence([.wait(forDuration: shownFor), .run { [weak self] in
            self?.pictures.run(.fadeAlpha(to: 0, duration: 0.5), withKey: "show")
            self?.dots.run(.fadeAlpha(to: 1, duration: 0.5), withKey: "show")
        }]), withKey: "hide")
    }

    /// This one is done.
    func tick(_ index: Int) { pieces[index].run(.fadeAlpha(to: 0.22, duration: 0.3)) }

    /// Makes the next one stand out, when they go in sequence.
    func highlight(_ index: Int) {
        for (i, piece) in pieces.enumerated() { piece.run(.scale(to: i == index ? 1.12 : 0.85, duration: 0.3), withKey: "size") }
    }
}
