import SwiftUI

@main
struct SWPPApp: App {
    @State private var isIntroFinished = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                if isIntroFinished {
                    Main()
                        .transition(.opacity)
                } else {
                    SplashScreen {
                        withAnimation(.easeOut(duration: 1)) {
                            isIntroFinished = true
                        }
                    }
                    .transition(.opacity)
                }
            }
        }
    }
}

#Preview {
    SplashScreen(onFinished: {})
}
