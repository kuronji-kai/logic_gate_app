import SwiftUI

struct HomeView: View {
    @StateObject private var sharedTutorialProgress = TutorialProgress()
    @StateObject private var viewModel = SandboxViewModel()
    @State private var showingTutorialList = false
    @State private var navigateToTutorialSandbox = false
    
    var body: some View {
        if #available(iOS 16.0, *) {
            NavigationStack {
                homeContent
            }
        } else {
            NavigationView {
                homeContent
            }
        }
    }
    
    private var homeContent: some View {
        VStack(spacing: 30) {
            VStack(spacing: 20) {
                Image(systemName: "cpu")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                
                Text("論理ゲート サンドボックス")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text("チュートリアルで基礎を学び、\n論理ゲートを自由に配置・接続して回路を作成")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 16) {
                    // チュートリアルボタン
                    Button(action: {
                        showingTutorialList = true
                    }) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Image(systemName: "graduationcap.fill")
                                        .font(.title2)
                                    Text("チュートリアル")
                                        .font(.headline)
                                }
                                
                                // 進捗表示
                                HStack(spacing: 4) {
                                    Text("進捗:")
                                        .font(.caption)
                                    Text("0/\(TutorialContent.allTutorials.count)")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                    Text("完了")
                                        .font(.caption)
                                }
                                .foregroundColor(.white.opacity(0.9))
                            }
                            
                            Spacer()
                            
                            VStack {
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                
                                if false {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.9))
                                }
                            }
                        }
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    
                    // 新しいサンドボックスボタン
                    NavigationLink(destination: SandboxModeView()) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                            Text("新しいサンドボックス")
                                .font(.headline)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("保存済みサンドボックス")
                            .font(.headline)
                            .padding(.leading, 4)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                            ForEach(0..<5) { slot in
                                SlotButton(
                                    slotNumber: slot,
                                    hasData: viewModel.hasDataInSlot(slot),
                                    onLoad: {
                                        // NavigationLink は直接的に使用せず、代わりに状態管理で対応
                                    },
                                    onDelete: {
                                        viewModel.clearSlot(slot)
                                    }
                                )
                            }
                        }
                    }
                }
                
                Spacer()
                
                VStack(spacing: 8) {
                    Text("はじめに")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("初めての方は「チュートリアル」から始めることをお勧めします\n基本的な論理ゲートの使い方を段階的に学習できます")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 20)
            .navigationTitle("")
            .navigationBarHidden(true)
            .onAppear {
                // HomeView表示時にスロットデータを確認
                print("🏠 HomeView appeared - TutorialProgress instance: \(ObjectIdentifier(sharedTutorialProgress))")
                print("🏠 Initial isActive state: \(sharedTutorialProgress.isActive)")
                
                // ViewModelにsharedTutorialProgressを設定
                viewModel.setTutorialProgress(sharedTutorialProgress)
            }
            .sheet(isPresented: $showingTutorialList) {
                TutorialListView(tutorialProgress: sharedTutorialProgress)
                    .onDisappear {
                        print("🏠 TutorialListView sheet dismissed")
                        print("🏠 Current tutorial state - isActive: \(sharedTutorialProgress.isActive)")
                        // Check if a tutorial was started during the sheet presentation
                        if sharedTutorialProgress.isActive {
                            print("🏠 Tutorial is active after sheet dismissal, triggering navigation")
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                print("🏠 Executing deferred navigation from sheet dismissal")
                                print("🏠 Before setting: navigateToTutorialSandbox = \(navigateToTutorialSandbox)")
                                navigateToTutorialSandbox = true
                                print("🏠 After setting: navigateToTutorialSandbox = \(navigateToTutorialSandbox)")
                            }
                        }
                    }
            }
            .fullScreenCover(isPresented: $navigateToTutorialSandbox) {
                NavigationView {
                    TutorialContainerView(tutorialProgress: sharedTutorialProgress)
                        .onAppear {
                            print("🏠 ✅ TutorialContainerView appeared - Navigation successful!")
                        }
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .navigationBarLeading) {
                                Button("戻る") {
                                    navigateToTutorialSandbox = false
                                    sharedTutorialProgress.exitTutorial()
                                }
                            }
                        }
                }
            }
            .onChange(of: navigateToTutorialSandbox) { oldValue, newValue in
                print("🏠 📱 NavigationLink state changed: navigateToTutorialSandbox = \(newValue)")
            }
            .onChange(of: sharedTutorialProgress.isActive) { oldValue, isActive in
                print("🏠 ⚡ onChange TRIGGERED - Tutorial isActive changed to: \(isActive)")
                print("🏠 HomeView TutorialProgress instance: \(ObjectIdentifier(sharedTutorialProgress))")
                if isActive {
                    print("🏠 Starting navigation to sandbox")
                    showingTutorialList = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        print("🏠 Executing navigation...")
                        print("🏠 Before onChange navigation: navigateToTutorialSandbox = \(navigateToTutorialSandbox)")
                        navigateToTutorialSandbox = true
                        print("🏠 After onChange navigation: navigateToTutorialSandbox = \(navigateToTutorialSandbox)")
                    }
                } else {
                    // Tutorial ended or was cancelled, reset navigation
                    print("🏠 Tutorial ended, resetting navigation state")
                    navigateToTutorialSandbox = false
                }
            }
            .onChange(of: sharedTutorialProgress.currentStepIndex) { oldValue, stepIndex in
                print("🏠 ⚡ Step index changed to: \(stepIndex)")
            }
            .onChange(of: showingTutorialList) { oldValue, isShowing in
                if !isShowing {
                    print("🏠 Tutorial list sheet was dismissed")
                    // Check if tutorial was started
                    if sharedTutorialProgress.isActive {
                        print("🏠 Tutorial is active after sheet dismissal, starting navigation")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            navigateToTutorialSandbox = true
                        }
                    }
                }
            }
    }
}

struct SlotButton: View {
    let slotNumber: Int
    let hasData: Bool
    let onLoad: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        VStack {
            if hasData {
                NavigationLink(destination: SandboxModeView(slotNumber: slotNumber)) {
                    SlotContent(slotNumber: slotNumber, hasData: hasData)
                }
                .buttonStyle(PlainButtonStyle())
                .contextMenu {
                    Button("削除", role: .destructive) {
                        onDelete()
                    }
                }
            } else {
                SlotContent(slotNumber: slotNumber, hasData: hasData)
                    .onTapGesture {
                        // 空のスロットは新しいサンドボックスへ
                    }
            }
        }
    }
}

struct SlotContent: View {
    let slotNumber: Int
    let hasData: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: hasData ? "doc.fill" : "doc")
                .font(.title2)
                .foregroundColor(hasData ? .blue : .gray)
            
            Text("スロット \(slotNumber + 1)")
                .font(.caption)
                .fontWeight(.medium)
            
            Text(hasData ? "データあり" : "空")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(height: 80)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(hasData ? Color.blue.opacity(0.1) : Color.gray.opacity(0.1))
                .stroke(hasData ? Color.blue.opacity(0.3) : Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    HomeView()
}