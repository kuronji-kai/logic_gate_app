import SwiftUI

struct TutorialInstructionView: View {
    @ObservedObject var tutorialProgress: TutorialProgress
    @State private var showHints = false
    @State private var currentHintIndex = 0
    @State private var showDetailedGuidance = false
    
    var body: some View {
        VStack(spacing: 0) {
            // 区切り線
            Divider()
            
            if tutorialProgress.isActive, let currentStep = tutorialProgress.currentStep {
                ScrollView {
                    VStack(spacing: 16) {
                        // ステップヘッダー
                        VStack(spacing: 8) {
                            HStack {
                                Text(currentStep.title)
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                // ステップタイプインジケーター
                                stepTypeIndicator(currentStep.type)
                            }
                            
                            // プログレスバー
                            VStack(spacing: 4) {
                                HStack {
                                    Text("進行状況")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Text("\(tutorialProgress.currentStepIndex + 1)/\(tutorialProgress.currentTutorial?.steps.count ?? 0)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                ProgressView(value: tutorialProgress.progress)
                                    .progressViewStyle(LinearProgressViewStyle())
                                    .scaleEffect(x: 1, y: 1.5, anchor: .center)
                            }
                        }
                        
                        // 指示内容
                        VStack(alignment: .leading, spacing: 12) {
                            ScrollView {
                                Text(formatInstructionText(currentStep.description))
                                    .font(dynamicFontSize(for: currentStep))
                                    .foregroundColor(.primary)
                                    .lineSpacing(6)
                                    .multilineTextAlignment(.leading)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(12)
                            }
                            .frame(maxHeight: maxInstructionHeight(for: currentStep))
                            
                            // ヒント・ガイダンスボタン
                            HStack(spacing: 12) {
                                // ヒントボタン
                                if !currentStep.hints.isEmpty {
                                    Button(action: {
                                        if showHints && currentHintIndex < currentStep.hints.count - 1 {
                                            currentHintIndex += 1
                                        } else if !showHints {
                                            showHints = true
                                            currentHintIndex = 0
                                        }
                                    }) {
                                        HStack(spacing: 4) {
                                            Image(systemName: "lightbulb.fill")
                                            Text(showHints ? "次のヒント" : "ヒント")
                                        }
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.orange)
                                        .cornerRadius(16)
                                    }
                                    .disabled(showHints && currentHintIndex >= currentStep.hints.count - 1)
                                }
                                
                                // 詳細ガイダンスボタン
                                if currentStep.detailedGuidance != nil {
                                    Button(action: {
                                        showDetailedGuidance.toggle()
                                    }) {
                                        HStack(spacing: 4) {
                                            Image(systemName: "info.circle.fill")
                                            Text("詳細ガイド")
                                        }
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.green)
                                        .cornerRadius(16)
                                    }
                                }
                                
                                Spacer()
                            }
                            
                            // ヒント表示
                            if showHints && currentHintIndex < currentStep.hints.count {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "lightbulb.fill")
                                            .foregroundColor(.orange)
                                            .font(.headline)
                                        Text("ヒント \(currentHintIndex + 1)/\(currentStep.hints.count)")
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .foregroundColor(.orange)
                                        Spacer()
                                    }
                                    .padding(.bottom, 4)
                                    
                                    ScrollView {
                                        Text(formatInstructionText(currentStep.hints[currentHintIndex]))
                                            .font(.callout)
                                            .lineSpacing(4)
                                            .foregroundColor(.primary)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 12)
                                            .background(Color.orange.opacity(0.15))
                                            .cornerRadius(12)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                                            )
                                    }
                                    .frame(maxHeight: 100)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 12)
                                .background(Color.orange.opacity(0.05))
                                .cornerRadius(16)
                            }
                            
                            // 詳細ガイダンス表示
                            if showDetailedGuidance, let guidance = currentStep.detailedGuidance {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "info.circle.fill")
                                            .foregroundColor(.green)
                                            .font(.headline)
                                        Text("詳細ガイダンス")
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .foregroundColor(.green)
                                        Spacer()
                                        Button(action: {
                                            showDetailedGuidance = false
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.secondary)
                                                .font(.title3)
                                        }
                                    }
                                    .padding(.bottom, 4)
                                    
                                    ScrollView {
                                        Text(formatInstructionText(guidance))
                                            .font(.callout)
                                            .lineSpacing(4)
                                            .foregroundColor(.primary)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 12)
                                            .background(Color.green.opacity(0.15))
                                            .cornerRadius(12)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(Color.green.opacity(0.3), lineWidth: 1)
                                            )
                                    }
                                    .frame(maxHeight: 150)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 12)
                                .background(Color.green.opacity(0.05))
                                .cornerRadius(16)
                            }
                            
                            // 答え合わせ表示（回路図、画像、またはテキスト回路図）
                            if let circuitData = currentStep.solutionCircuit {
                                // 回路データが設定されている場合（最優先）
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "checkmark.seal.fill")
                                            .foregroundColor(.blue)
                                            .font(.headline)
                                        Text("答え合わせ - 完成例")
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .foregroundColor(.blue)
                                        Spacer()
                                    }
                                    .padding(.bottom, 4)

                                    // 実際のノードを使った回路図
                                    CircuitDiagramView(
                                        nodes: circuitData.nodes,
                                        connections: circuitData.connections
                                    )
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.blue.opacity(0.3), lineWidth: 2)
                                    )
                                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)

                                    Text("💡 この完成例を参考に、自分の回路と比較してみましょう")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .padding(.horizontal, 8)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 12)
                                .background(Color.blue.opacity(0.05))
                                .cornerRadius(16)
                            } else if let imageName = currentStep.solutionImageName {
                                // 画像が設定されている場合
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "checkmark.seal.fill")
                                            .foregroundColor(.blue)
                                            .font(.headline)
                                        Text("答え合わせ - 完成例")
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .foregroundColor(.blue)
                                        Spacer()
                                    }
                                    .padding(.bottom, 4)

                                    // スクリーンショット画像
                                    Image(imageName)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(maxHeight: 300)
                                        .cornerRadius(12)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.blue.opacity(0.3), lineWidth: 2)
                                        )
                                        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)

                                    Text("💡 この完成例を参考に、自分の回路と比較してみましょう")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .padding(.horizontal, 8)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 12)
                                .background(Color.blue.opacity(0.05))
                                .cornerRadius(16)
                            } else if isLastStep {
                                // 画像がない場合は従来のテキスト回路図を表示
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "checkmark.seal.fill")
                                            .foregroundColor(.blue)
                                            .font(.headline)
                                        Text("完成系回路図")
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .foregroundColor(.blue)
                                        Spacer()
                                    }
                                    .padding(.bottom, 4)

                                    ScrollView {
                                        Text(getSolutionDiagram(currentStep))
                                            .font(.system(.callout, design: .monospaced))
                                            .lineSpacing(2)
                                            .foregroundColor(.primary)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 12)
                                            .background(Color.blue.opacity(0.05))
                                            .cornerRadius(12)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                                            )
                                    }
                                    .frame(maxHeight: 120)

                                    Text("💡 この回路図を参考に、自分の回路と比較してみましょう")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .padding(.horizontal, 8)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 12)
                                .background(Color.blue.opacity(0.05))
                                .cornerRadius(16)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                
                // 下部コントロールエリア
                VStack(spacing: 0) {
                    Divider()
                    
                    HStack(spacing: 16) {
                        // 戻るボタン
                        Button(action: {
                            tutorialProgress.previousStep()
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text("戻る")
                            }
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        }
                        .disabled(tutorialProgress.currentStepIndex == 0)
                        
                        Spacer()
                        
                        // スキップボタン（interactive/validationステップの場合）
                        if currentStep.type == .interactive || currentStep.type == .validation {
                            Button(action: {
                                tutorialProgress.nextStep()
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "forward.fill")
                                    Text("スキップ")
                                }
                                .font(.subheadline)
                                .foregroundColor(.orange)
                            }
                        }
                        
                        // 次へボタン
                        Button(action: {
                            tutorialProgress.nextStep()
                        }) {
                            HStack(spacing: 4) {
                                Text(tutorialProgress.currentStepIndex == (tutorialProgress.currentTutorial?.steps.count ?? 1) - 1 ? "完了" : "次へ")
                                if tutorialProgress.currentStepIndex < (tutorialProgress.currentTutorial?.steps.count ?? 1) - 1 {
                                    Image(systemName: "chevron.right")
                                } else {
                                    Image(systemName: "checkmark")
                                }
                            }
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 8)
                            .background(nextButtonColor(for: currentStep.type))
                            .cornerRadius(20)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(.systemBackground))
                }
            } else {
                // チュートリアル非アクティブ時
                VStack {
                    Text("チュートリアルが読み込まれていません")
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onChange(of: tutorialProgress.currentStepIndex) { oldValue, newValue in
            // ステップが変わったらヒント状態をリセット
            showHints = false
            currentHintIndex = 0
            showDetailedGuidance = false
        }
    }
    
    private func stepTypeIndicator(_ type: TutorialStepType) -> some View {
        Group {
            switch type {
            case .explanation:
                Label("説明", systemImage: "info.circle.fill")
                    .font(.caption)
                    .foregroundColor(.blue)
            case .interactive:
                Label("操作", systemImage: "hand.tap.fill")
                    .font(.caption)
                    .foregroundColor(.orange)
            case .validation:
                Label("確認", systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundColor(.green)
            }
        }
    }
    
    private func nextButtonColor(for type: TutorialStepType) -> Color {
        switch type {
        case .explanation:
            return .blue
        case .interactive:
            return .orange
        case .validation:
            return .green
        }
    }
    
    // 難易度に応じた動的フォントサイズ
    private func dynamicFontSize(for step: TutorialStep) -> Font {
        let descriptionLength = step.description.count
        
        if descriptionLength > 500 {
            return .callout  // 長い説明の場合は小さく
        } else if descriptionLength > 200 {
            return .body     // 中程度の説明
        } else {
            return .body     // 短い説明の場合は標準
        }
    }
    
    // 指示文の最大高さを動的に設定
    private func maxInstructionHeight(for step: TutorialStep) -> CGFloat {
        let descriptionLength = step.description.count
        
        if descriptionLength > 800 {
            return 200  // 非常に長い場合
        } else if descriptionLength > 400 {
            return 150  // 長い場合
        } else {
            return 120  // 標準
        }
    }
    
    // テキストフォーマット関数
    private func formatInstructionText(_ text: String) -> String {
        // 改行の統一とスペースの調整
        return text
            .replacingOccurrences(of: "\n\n", with: "\n")
            .replacingOccurrences(of: "  ", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // 最終ステップかどうかを判定
    private var isLastStep: Bool {
        return tutorialProgress.currentStepIndex == (tutorialProgress.currentTutorial?.steps.count ?? 1) - 1
    }
    
    // 完成系回路図を取得
    private func getSolutionDiagram(_ step: TutorialStep) -> String {
        // チュートリアルの種類に応じて回路図を返す
        guard let tutorial = tutorialProgress.currentTutorial else { return "" }
        
        switch tutorial.title {
        case "論理ゲート入門":
            return """
            ANDゲート回路図:
            
            [入力A] ──┐
                      ├─── [AND] ──── [出力]
            [入力B] ──┘
            
            真理値表:
            A | B | 出力
            0 | 0 | 0
            0 | 1 | 0
            1 | 0 | 0
            1 | 1 | 1
            """
            
        case "ORゲートを学ぼう":
            return """
            ORゲート回路図:
            
            [入力A] ──┐
                      ├─── [OR] ──── [出力]
            [入力B] ──┘
            
            真理値表:
            A | B | 出力
            0 | 0 | 0
            0 | 1 | 1
            1 | 0 | 1
            1 | 1 | 1
            """
            
        case "NOTゲートを学ぼう":
            return """
            NOTゲート回路図:
            
            [入力A] ──── [NOT] ──── [出力]
            
            真理値表:
            A | 出力
            0 | 1
            1 | 0
            """
            
        case "半加算器を作ろう":
            return """
            半加算器回路図:
            
            [入力A] ──┬─── [XOR] ──── [Sum出力]
                      │
                      └─── [AND] ──── [Carry出力]
                      │
            [入力B] ──┴───────────────────
            
            Sum = A XOR B
            Carry = A AND B
            """
            
        case "2ビット比較器を作ろう":
            return """
            2ビット比較器回路図:
            
            [A1] ──┬─── [比較回路] ──── [A>B]
            [A0] ──┤              ├─── [A=B]
            [B1] ──┤              └─── [A<B]
            [B0] ──┘
            
            複数のAND/OR/NOTゲートを組み合わせ
            """
            
        case "SRラッチ（メモリセル）を作ろう":
            return """
            SRラッチ回路図:
            
            [S] ──── [NOR] ──┬─── [Q]
                       ┌─────┘
                       │
            [R] ──── [NOR] ──┴─── [Q̄]
                       └─────┐
                             │
            
            クロスカップリング構造
            """
            
        default:
            return """
            完成系回路図
            
            各ノードを適切に配置し、
            論理ゲートで接続して
            期待される動作を実現しましょう。
            
            真理値表で動作を確認できます。
            """
        }
    }
}

#Preview {
    TutorialInstructionView(tutorialProgress: {
        let progress = TutorialProgress()
        progress.startTutorial(TutorialContent.basicLogicGatesTutorial)
        return progress
    }())
}