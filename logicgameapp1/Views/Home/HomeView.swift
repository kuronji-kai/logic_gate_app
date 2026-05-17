import SwiftUI

struct HomeView: View {
    private let appTitle = "ロンリの泉！"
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
        ScrollView {
            VStack(spacing: 30) {
                VStack(spacing: 16) {
                    Image(systemName: "cpu")
                        .font(.system(size: 72))
                        .foregroundColor(.blue)
                    
                    Text(appTitle)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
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
                                    Text("\(completedTutorialCount)/\(TutorialContent.allTutorials.count)")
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
                                
                                if completedTutorialCount == TutorialContent.allTutorials.count {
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
                
                VStack(spacing: 8) {
                    Text("はじめに")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("初めての方は「チュートリアル」から始めることをお勧めします\n基本的な論理ゲートの使い方を段階的に学習できます")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.vertical, 24)
            .padding(.horizontal, 20)
        }
            .navigationTitle("")
            .navigationBarHidden(true)
            .onAppear {
                // ViewModelにsharedTutorialProgressを設定
                viewModel.setTutorialProgress(sharedTutorialProgress)
            }
            .sheet(isPresented: $showingTutorialList) {
                TutorialListView(tutorialProgress: sharedTutorialProgress)
                    .onDisappear {
                        // Check if a tutorial was started during the sheet presentation
                        if sharedTutorialProgress.isActive {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                navigateToTutorialSandbox = true
                            }
                        }
                    }
            }
            .fullScreenCover(isPresented: $navigateToTutorialSandbox) {
                NavigationView {
                    TutorialContainerView(tutorialProgress: sharedTutorialProgress)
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
            .onChange(of: sharedTutorialProgress.isActive) { oldValue, isActive in
                if isActive {
                    showingTutorialList = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        navigateToTutorialSandbox = true
                    }
                } else {
                    // Tutorial ended or was cancelled, reset navigation
                    navigateToTutorialSandbox = false
                }
            }
            .onChange(of: showingTutorialList) { oldValue, isShowing in
                if !isShowing {
                    // Check if tutorial was started
                    if sharedTutorialProgress.isActive {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            navigateToTutorialSandbox = true
                        }
                    }
                }
            }
    }
    
    private var completedTutorialCount: Int {
        sharedTutorialProgress.completedTutorials.count
    }
}

struct SlotButton: View {
    let slotNumber: Int
    let hasData: Bool
    let onLoad: () -> Void
    let onDelete: () -> Void
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        VStack {
            if hasData {
                NavigationLink(destination: SandboxModeView(slotNumber: slotNumber)) {
                    SlotContent(slotNumber: slotNumber, hasData: hasData)
                }
                .buttonStyle(PlainButtonStyle())
                .contextMenu {
                    Button("削除", role: .destructive) {
                        showingDeleteConfirmation = true
                    }
                }
                .confirmationDialog(
                    "スロット \(slotNumber + 1) を削除しますか？",
                    isPresented: $showingDeleteConfirmation,
                    titleVisibility: .visible
                ) {
                    Button("削除", role: .destructive) {
                        onDelete()
                    }
                    Button("キャンセル", role: .cancel) {}
                } message: {
                    Text("保存したサンドボックスのデータが消えます。")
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
            Image(systemName: hasData ? "folder.fill" : "folder")
                .font(.title2)
                .foregroundColor(hasData ? .blue : .gray)
            
            Text("スロット \(slotNumber + 1)")
                .font(.caption)
                .fontWeight(.medium)
            
            Text(hasData ? "保存済み" : "未保存")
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
