import SwiftUI

struct TutorialOverlayView: View {
    @ObservedObject var tutorialProgress: TutorialProgress
    @State private var showFullDescription = false
    @State private var showHints = false
    @State private var currentHintIndex = 0
    @State private var showDetailedGuidance = false
    
    var body: some View {
        // 新しいレイアウトでは、このオーバーレイは使用しない
        EmptyView()
    }
}

#Preview {
    TutorialOverlayView(tutorialProgress: {
        let progress = TutorialProgress()
        progress.startTutorial(TutorialContent.basicLogicGatesTutorial)
        return progress
    }())
}