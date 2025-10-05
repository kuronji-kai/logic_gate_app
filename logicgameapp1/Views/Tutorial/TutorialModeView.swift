import SwiftUI

struct TutorialModeView: View {
    @StateObject private var sandboxViewModel = SandboxViewModel()
    @State private var showingTutorialList = true
    @State private var navigateToSandbox = false
    
    var body: some View {
        ZStack {
            // メインのサンドボックス画面
            if navigateToSandbox {
                TutorialSandboxView(viewModel: sandboxViewModel)
            } else {
                // 初期状態では背景色を表示
                Color.gray.opacity(0.1)
                    .ignoresSafeArea()
                
                VStack {
                    Spacer()
                    
                    VStack(spacing: 16) {
                        Image(systemName: "graduationcap.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)
                        
                        Text("チュートリアル")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("学習したいチュートリアルを選択してください")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    Spacer()
                }
            }
        }
        .navigationTitle("チュートリアル")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingTutorialList) {
            TutorialListView(tutorialProgress: sandboxViewModel.tutorialProgress)
        }
        .onChange(of: sandboxViewModel.tutorialProgress.isActive) { oldValue, isActive in
            print("🎓 Tutorial isActive changed to: \(isActive)")
            if isActive {
                showingTutorialList = false
                navigateToSandbox = true
            }
        }
        .onAppear {
            print("🎓 TutorialModeView appeared")
            showingTutorialList = true
        }
    }
}

#Preview {
    NavigationView {
        TutorialModeView()
    }
}