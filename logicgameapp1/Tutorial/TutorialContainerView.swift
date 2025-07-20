import SwiftUI

struct TutorialContainerView: View {
    @ObservedObject var tutorialProgress: TutorialProgress
    @StateObject private var sandboxVM = SandboxViewModel()
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // 上部: サンドボックスエリア (60%の高さ)
                TutorialSandboxView(viewModel: sandboxVM)
                    .frame(height: geometry.size.height * 0.6)
                    .clipped()
                
                // 下部: チュートリアル指示エリア (40%の高さ)
                TutorialInstructionView(tutorialProgress: tutorialProgress)
                    .frame(height: geometry.size.height * 0.4)
                    .background(Color(.systemBackground))
            }
        }
        .navigationTitle("チュートリアル")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            print("🎓 TutorialContainerView appeared - isActive: \(tutorialProgress.isActive)")
            print("🎓 TutorialContainerView TutorialProgress instance: \(ObjectIdentifier(tutorialProgress))")
            
            // Ensure we have a valid tutorial state
            if tutorialProgress.isActive {
                print("🎓 Tutorial is active, current tutorial: \(tutorialProgress.currentTutorial?.title ?? "nil")")
                print("🎓 Current step: \(tutorialProgress.currentStepIndex)")
            } else {
                print("🎓 ⚠️ WARNING: TutorialContainerView appeared but tutorial is not active!")
            }
            
            // Pass the tutorial progress to the sandbox view model
            sandboxVM.setTutorialProgress(tutorialProgress)
        }
    }
}

#Preview {
    let progress = TutorialProgress()
    progress.startTutorial(TutorialContent.basicLogicGatesTutorial)
    return NavigationView {
        TutorialContainerView(tutorialProgress: progress)
    }
}