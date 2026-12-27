import UIKit

/// The whole game uses these muted colours. No pure white, pure black or full saturation.
/// The same hex values are listed in docs/ART.md for the SVG files.
enum Palette {
    static let wall = UIColor(hex: 0xEFE6D8)
    static let wallShade = UIColor(hex: 0xE3D7C5)
    static let tile = UIColor(hex: 0xEBE1D1)
    static let cloth = UIColor(hex: 0xC9D2BD)
    static let clothStripe = UIColor(hex: 0xC1CBB3)
    static let clothEdge = UIColor(hex: 0xAFBBA0)
    static let counter = UIColor(hex: 0xD9BF9C)
    static let counterEdge = UIColor(hex: 0xC2A27A)
    static let cream = UIColor(hex: 0xFAF4E8)
    static let ink = UIColor(hex: 0x5B4A42)
    static let tomato = UIColor(hex: 0xC9675A)
    static let carrot = UIColor(hex: 0xDB9A5E)
    static let butter = UIColor(hex: 0xE8CB85)
    static let leaf = UIColor(hex: 0x8FA77A)
    static let sky = UIColor(hex: 0xA9C3C9)
    static let berry = UIColor(hex: 0x7E88AD)
    static let dough = UIColor(hex: 0xEBD3A8)
    static let syrup = UIColor(hex: 0xA3683C)
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }

    /// Even mix of several colours, for soups and smoothies.
    static func blend(_ colors: [UIColor]) -> UIColor {
        guard !colors.isEmpty else { return Palette.butter }
        var sum = (r: CGFloat(0), g: CGFloat(0), b: CGFloat(0))
        for color in colors {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
            color.getRed(&r, green: &g, blue: &b, alpha: nil)
            sum.r += r; sum.g += g; sum.b += b
        }
        let n = CGFloat(colors.count)
        return UIColor(red: sum.r / n, green: sum.g / n, blue: sum.b / n, alpha: 1)
    }
}
