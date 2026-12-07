import SceneKit
import UIKit

enum BadgeFactory {
    static func make(
        text: String,
        fill: UIColor,
        ink: UIColor,
        glow: UIColor? = nil
    ) -> SCNNode {
        let image = render(text: text, fill: fill, ink: ink)
        let plane = SCNPlane(width: 0.95, height: 0.42)
        let mat = SCNMaterial()
        mat.diffuse.contents = image
        mat.emission.contents = image
        mat.lightingModel = .constant
        mat.isDoubleSided = true
        mat.transparencyMode = .aOne
        mat.writesToDepthBuffer = false
        plane.firstMaterial = mat
        let node = SCNNode(geometry: plane)
        node.name = "badge"
        let constraint = SCNBillboardConstraint()
        constraint.freeAxes = .all
        node.constraints = [constraint]
        node.renderingOrder = 20
        return node
    }

    static func render(text: String, fill: UIColor, ink: UIColor) -> UIImage {
        let size = CGSize(width: 360, height: 160)
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        format.scale = 2
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: 8, dy: 8)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: 70)
            fill.setFill()
            path.fill()
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .center
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 78, weight: .heavy),
                .foregroundColor: ink,
                .paragraphStyle: paragraph
            ]
            let ns = text as NSString
            let textRect = rect.offsetBy(dx: 0, dy: 18)
            ns.draw(in: textRect, withAttributes: attrs)
        }
    }
}
