import Foundation
import SwiftUI

// チュートリアルステップの種類
enum TutorialStepType: String, Codable {
    case explanation = "explanation"    // 説明のみ
    case interactive = "interactive"   // ユーザーの操作が必要
    case validation = "validation"    // 特定の条件を満たすまで進行不可
}

/**
 * チュートリアルの個別ステップ
 *
 * 各ステップには説明、検証条件、ヒント、答え合わせ画像などが含まれます。
 */
struct TutorialStep: Identifiable, Codable {
    let id = UUID()
    let title: String
    let description: String
    let type: TutorialStepType
    let targetAction: String?  // 期待される操作（例："place_input", "connect_gates"）
    let highlightElements: [String]  // ハイライトすべき要素のID
    let validationCriteria: ValidationCriteria?
    let hints: [String]  // ヒントのリスト（段階的に表示）
    let detailedGuidance: String?  // 詳細なガイダンス
    let visualGuides: [String]?  // 視覚的ガイドの説明
    let autoDemo: Bool  // 自動デモ実行可能か
    let solutionImageName: String?  // 答え合わせ用の画像ファイル名
    let solutionCircuit: CircuitDiagramData?  // 答え合わせ用の回路データ

    // CodingKeysでidを除外
    enum CodingKeys: String, CodingKey {
        case title, description, type, targetAction, highlightElements
        case validationCriteria, hints, detailedGuidance, visualGuides, autoDemo, solutionImageName, solutionCircuit
    }
    
    /**
     * TutorialStepの初期化
     *
     * - Parameter title: ステップのタイトル
     * - Parameter description: ステップの説明
     * - Parameter type: ステップの種類
     * - Parameter targetAction: 期待される操作
     * - Parameter highlightElements: ハイライトすべき要素
     * - Parameter validationCriteria: 検証条件
     * - Parameter hints: ヒントのリスト
     * - Parameter detailedGuidance: 詳細なガイダンス
     * - Parameter visualGuides: 視覚的ガイドの説明
     * - Parameter autoDemo: 自動デモ実行可能か
     * - Parameter solutionImageName: 答え合わせ用の画像ファイル名
     * - Parameter solutionCircuit: 答え合わせ用の回路データ
     */
    init(
        title: String,
        description: String,
        type: TutorialStepType,
        targetAction: String?,
        highlightElements: [String],
        validationCriteria: ValidationCriteria?,
        hints: [String] = [],
        detailedGuidance: String? = nil,
        visualGuides: [String]? = nil,
        autoDemo: Bool = false,
        solutionImageName: String? = nil,
        solutionCircuit: CircuitDiagramData? = nil
    ) {
        self.title = title
        self.description = description
        self.type = type
        self.targetAction = targetAction
        self.highlightElements = highlightElements
        self.validationCriteria = validationCriteria
        self.hints = hints
        self.detailedGuidance = detailedGuidance
        self.visualGuides = visualGuides
        self.autoDemo = autoDemo
        self.solutionImageName = solutionImageName
        self.solutionCircuit = solutionCircuit
    }
}

// バリデーション条件
struct ValidationCriteria: Codable {
    let requiredNodes: [String]?     // 必要なノードタイプ
    let requiredConnections: Int?    // 必要な接続数
    let expectedOutput: Bool?        // 期待される出力値
    let customValidation: String?    // カスタム検証ロジック
}

// チュートリアル全体
struct Tutorial: Identifiable, Codable {
    let id = UUID()
    let title: String
    let description: String
    let difficulty: TutorialDifficulty
    let estimatedTime: Int  // 推定完了時間（分）
    let steps: [TutorialStep]
    let prerequisites: [String]  // 前提条件
    let learningObjectives: [String]  // 学習目標

    // CodingKeysでidを除外
    enum CodingKeys: String, CodingKey {
        case title, description, difficulty, estimatedTime
        case steps, prerequisites, learningObjectives
    }
    
    init(title: String, description: String, difficulty: TutorialDifficulty, estimatedTime: Int, steps: [TutorialStep], prerequisites: [String], learningObjectives: [String]) {
        self.title = title
        self.description = description
        self.difficulty = difficulty
        self.estimatedTime = estimatedTime
        self.steps = steps
        self.prerequisites = prerequisites
        self.learningObjectives = learningObjectives
    }
}

enum TutorialDifficulty: String, CaseIterable, Codable {
    case beginner = "初級"
    case intermediate = "中級"
    case advanced = "上級"
}

// チュートリアル進行状況
class TutorialProgress: ObservableObject {
    private static let completedTutorialTitlesKey = "completedTutorialTitles"
    
    @Published var currentTutorial: Tutorial?
    @Published var currentStepIndex: Int = 0
    @Published var isActive: Bool = false
    @Published var completedSteps: Set<UUID> = []
    @Published var completedTutorials: Set<UUID> = []
    @Published var hintsUsed: [UUID: Int] = [:]  // ステップごとのヒント使用回数
    
    private var completedTutorialTitles: Set<String> = []
    
    init() {
        loadCompletedTutorials()
    }
    
    var currentStep: TutorialStep? {
        guard let tutorial = currentTutorial,
              currentStepIndex < tutorial.steps.count else { return nil }
        return tutorial.steps[currentStepIndex]
    }
    
    var progress: Float {
        guard let tutorial = currentTutorial else { return 0 }
        return Float(currentStepIndex) / Float(tutorial.steps.count)
    }
    
    func startTutorial(_ tutorial: Tutorial) {
        currentTutorial = tutorial
        currentStepIndex = 0
        isActive = true
        completedSteps.removeAll()
        
        // Force a SwiftUI update notification
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func nextStep() {
        guard let tutorial = currentTutorial else { return }
        
        if let currentStep = currentStep {
            completedSteps.insert(currentStep.id)
        }
        
        if currentStepIndex < tutorial.steps.count - 1 {
            currentStepIndex += 1
        } else {
            completeTutorial()
        }
    }
    
    func previousStep() {
        if currentStepIndex > 0 {
            currentStepIndex -= 1
        }
    }
    
    func completeTutorial() {
        if let tutorial = currentTutorial {
            completedTutorials.insert(tutorial.id)
            completedTutorialTitles.insert(tutorial.title)
            saveCompletedTutorials()
        }
        isActive = false
        currentTutorial = nil
        currentStepIndex = 0
    }
    
    func exitTutorial() {
        isActive = false
        currentTutorial = nil
        currentStepIndex = 0
    }
    
    private func loadCompletedTutorials() {
        let savedTitles = UserDefaults.standard.stringArray(forKey: Self.completedTutorialTitlesKey) ?? []
        completedTutorialTitles = Set(savedTitles)
        completedTutorials = Set(
            TutorialContent.allTutorials
                .filter { completedTutorialTitles.contains($0.title) }
                .map { $0.id }
        )
    }
    
    private func saveCompletedTutorials() {
        UserDefaults.standard.set(
            Array(completedTutorialTitles).sorted(),
            forKey: Self.completedTutorialTitlesKey
        )
    }
}
