import SceneKit
import SwiftUI
import UIKit

enum Palette {
    static let navyHex: UInt32 = 0x0B1220
    static let tealHex: UInt32 = 0x2EE6D6
    static let coralHex: UInt32 = 0xFF6B5B
    static let violetHex: UInt32 = 0x7B6CFF
    static let goldHex: UInt32 = 0xFFC857
    static let creamHex: UInt32 = 0xF5F1E9

    static let navy = UIColor(hex: navyHex)
    static let teal = UIColor(hex: tealHex)
    static let coral = UIColor(hex: coralHex)
    static let violet = UIColor(hex: violetHex)
    static let gold = UIColor(hex: goldHex)
    static let cream = UIColor(hex: creamHex)

    static let asphalt = UIColor(hex: 0x141C2E)
    static let asphaltDark = UIColor(hex: 0x0E1626)
    static let building = UIColor(hex: 0x151D30)
    static let buildingHi = UIColor(hex: 0x1C2740)
    static let visor = UIColor(hex: 0x1A2233)
    static let windowGlow = UIColor(hex: 0xFFE9A8)
    static let spike = UIColor(hex: 0xFF4A5A)
    static let pickupGreen = UIColor(hex: 0x3DFF9A)
    static let ink = UIColor(hex: 0x121A2C)
    static let rim = UIColor(white: 0.92, alpha: 1)

    static let navySwift = Color(uiColor: navy)
    static let tealSwift = Color(uiColor: teal)
    static let coralSwift = Color(uiColor: coral)
    static let violetSwift = Color(uiColor: violet)
    static let goldSwift = Color(uiColor: gold)
    static let creamSwift = Color(uiColor: cream)
    static let inkSwift = Color(uiColor: ink)
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }

    func emissive(_ gain: CGFloat = 1.0) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return UIColor(
            red: min(1, r * gain),
            green: min(1, g * gain),
            blue: min(1, b * gain),
            alpha: a
        )
    }
}

enum Mat {
    static func plastic(_ color: UIColor, roughness: CGFloat = 0.42, metal: CGFloat = 0.04) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        m.diffuse.contents = color
        m.roughness.contents = roughness
        m.metalness.contents = metal
        m.emission.contents = UIColor.black
        m.locksAmbientWithDiffuse = true
        return m
    }

    static func glow(_ color: UIColor, amount: CGFloat = 0.55) -> SCNMaterial {
        let m = plastic(color, roughness: 0.22, metal: 0.08)
        m.emission.contents = color.emissive(0.6 + amount)
        return m
    }

    static func asphalt() -> SCNMaterial {
        plastic(Palette.asphalt, roughness: 0.85, metal: 0.0)
    }
}
