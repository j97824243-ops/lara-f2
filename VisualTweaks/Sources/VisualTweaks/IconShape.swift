import SwiftUI

public struct IconShape: View {
    public enum Style: String, CaseIterable {
        case rounded, circle, squircle
    }
    public var image: Image
    public var style: Style
    public var size: CGFloat

    public init(image: Image, style: Style = .squircle, size: CGFloat = 64) {
        self.image = image
        self.style = style
        self.size = size
    }

    @ViewBuilder private var silhouette: some View {
        switch style {
        case .rounded: RoundedRectangle(cornerRadius: size * 0.17)
        case .circle: Circle()
        case .squircle: RoundedRectangle(cornerRadius: size * 0.29, style: .continuous)
        }
    }

    public var body: some View {
        image.resizable().scaledToFit()
            .frame(width: size, height: size)
            .mask(silhouette)
    }
}
