import SwiftUI

struct TutorialListView: View {
    @ObservedObject var tutorialProgress: TutorialProgress
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 16) {
                    // ヘッダー
                    VStack(alignment: .leading, spacing: 8) {
                        Text("チュートリアル")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("段階的に論理回路の基礎を学びましょう")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    
                    // 基礎編チュートリアル
                    VStack(alignment: .leading, spacing: 8) {
                        Text("基礎編")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                        
                        Text("論理ゲートの基本概念を学習します")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        ForEach(TutorialContent.allTutorials.filter { $0.difficulty == .beginner }) { tutorial in
                            TutorialCard(
                                tutorial: tutorial,
                                isCompleted: tutorialProgress.completedTutorials.contains(tutorial.id),
                                onStart: {
                                    print("📚 Tutorial start button pressed for: \(tutorial.title)")
                                    print("📚 TutorialProgress instance: \(ObjectIdentifier(tutorialProgress))")
                                    
                                    // First dismiss the sheet, then start tutorial with a delay
                                    dismiss()
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                        print("📚 Starting tutorial after sheet dismissal")
                                        tutorialProgress.startTutorial(tutorial)
                                        print("📚 After start - isActive: \(tutorialProgress.isActive)")
                                    }
                                }
                            )
                            .padding(.horizontal)
                        }
                    }
                    
                    // 中級編チュートリアル
                    VStack(alignment: .leading, spacing: 8) {
                        Text("中級編")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                            .padding(.top, 24)
                        
                        Text("より高度な論理ゲートの応用を学習します")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        ForEach(TutorialContent.allTutorials.filter { $0.difficulty == .intermediate }) { tutorial in
                            TutorialCard(
                                tutorial: tutorial,
                                isCompleted: tutorialProgress.completedTutorials.contains(tutorial.id),
                                onStart: {
                                    print("📚 Tutorial start button pressed for: \(tutorial.title)")
                                    print("📚 TutorialProgress instance: \(ObjectIdentifier(tutorialProgress))")
                                    
                                    // First dismiss the sheet, then start tutorial with a delay
                                    dismiss()
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                        print("📚 Starting tutorial after sheet dismissal")
                                        tutorialProgress.startTutorial(tutorial)
                                        print("📚 After start - isActive: \(tutorialProgress.isActive)")
                                    }
                                }
                            )
                            .padding(.horizontal)
                        }
                    }
                    
                    // 応用編チュートリアル
                    VStack(alignment: .leading, spacing: 8) {
                        Text("応用編")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                            .padding(.top, 24)
                        
                        Text("実用的な論理回路の設計と構築を学習します")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        ForEach(TutorialContent.allTutorials.filter { $0.difficulty == .advanced }) { tutorial in
                            TutorialCard(
                                tutorial: tutorial,
                                isCompleted: tutorialProgress.completedTutorials.contains(tutorial.id),
                                onStart: {
                                    print("📚 Tutorial start button pressed for: \(tutorial.title)")
                                    print("📚 TutorialProgress instance: \(ObjectIdentifier(tutorialProgress))")
                                    
                                    // First dismiss the sheet, then start tutorial with a delay
                                    dismiss()
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                        print("📚 Starting tutorial after sheet dismissal")
                                        tutorialProgress.startTutorial(tutorial)
                                        print("📚 After start - isActive: \(tutorialProgress.isActive)")
                                    }
                                }
                            )
                            .padding(.horizontal)
                        }
                    }
                    
                    // フッター
                    VStack(spacing: 8) {
                        Text("さらにチュートリアルが追加予定です")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("完了したチュートリアル: \(tutorialProgress.completedTutorials.count)/\(TutorialContent.allTutorials.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 32)
                }
                .padding(.vertical)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct TutorialCard: View {
    let tutorial: Tutorial
    let isCompleted: Bool
    let onStart: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // ヘッダー
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(tutorial.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(tutorial.difficulty.rawValue)
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(difficultyColor)
                        .cornerRadius(4)
                }
                
                Spacer()
                
                if isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.title2)
                }
            }
            
            // 説明
            Text(tutorial.description)
                .font(.callout)
                .foregroundColor(.secondary)
                .lineLimit(4)
                .fixedSize(horizontal: false, vertical: true)
            
            // 詳細情報
            HStack(spacing: 16) {
                Label("\(tutorial.estimatedTime)分", systemImage: "clock")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Label("\(tutorial.steps.count)ステップ", systemImage: "list.number")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // 前提条件
            if !tutorial.prerequisites.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("前提条件:")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    
                    ForEach(tutorial.prerequisites, id: \.self) { prerequisite in
                        Text("• \(prerequisite)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            // 学習目標
            if !tutorial.learningObjectives.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("学習目標:")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    
                    ForEach(tutorial.learningObjectives.prefix(2), id: \.self) { objective in
                        Text("• \(objective)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if tutorial.learningObjectives.count > 2 {
                        Text("• その他\(tutorial.learningObjectives.count - 2)項目")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            // 開始ボタン
            Button(action: onStart) {
                HStack {
                    Image(systemName: isCompleted ? "arrow.clockwise" : "play.fill")
                    Text(isCompleted ? "再学習" : "開始")
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(isCompleted ? Color.orange : Color.blue)
                .cornerRadius(8)
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    private var difficultyColor: Color {
        switch tutorial.difficulty {
        case .beginner:
            return .green
        case .intermediate:
            return .orange
        case .advanced:
            return .red
        }
    }
}

#Preview {
    TutorialListView(tutorialProgress: TutorialProgress())
}