import SwiftUI

struct ScreenBackground: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    var imageName: String = "img_background"
    var opacity: Double?

    func body(content: Content) -> some View {
        let resolvedOpacity = opacity ?? (colorScheme == .light ? 0.08 : 0.28)
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                Color("AppBackground")
                    .overlay {
                        Image(imageName)
                            .resizable()
                            .scaledToFill()
                            .opacity(resolvedOpacity)
                    }
                    .clipped()
                    .ignoresSafeArea()
            }
    }
}

extension View {
    func screenBackground(_ imageName: String = "img_background", opacity: Double? = nil) -> some View {
        modifier(ScreenBackground(imageName: imageName, opacity: opacity))
    }
}
