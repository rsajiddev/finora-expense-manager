import SwiftUI

struct CardSurface: ViewModifier {
    var color: Color = .homeCardSurface
    var radius: CGFloat = 18

    func body(content: Content) -> some View {
        content.background(color, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

extension View {
    func cardSurface(color: Color = .homeCardSurface, radius: CGFloat = 18) -> some View {
        modifier(CardSurface(color: color, radius: radius))
    }
}
