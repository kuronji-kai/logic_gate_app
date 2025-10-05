import Foundation
import SwiftUI

// チュートリアルステップの種類
enum TutorialStepType: String, Codable {
    case explanation = "explanation"    // 説明のみ
    case interactive = "interactive"   // ユーザーの操作が必要
    case validation = "validation"    // 特定の条件を満たすまで進行不可
}

// チュートリアルの個別ステップ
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

    // CodingKeysでidを除外
    enum CodingKeys: String, CodingKey {
        case title, description, type, targetAction, highlightElements
        case validationCriteria, hints, detailedGuidance, visualGuides, autoDemo
    }
    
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
        autoDemo: Bool = false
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
    @Published var currentTutorial: Tutorial?
    @Published var currentStepIndex: Int = 0
    @Published var isActive: Bool = false
    @Published var completedSteps: Set<UUID> = []
    @Published var completedTutorials: Set<UUID> = []
    @Published var hintsUsed: [UUID: Int] = [:]  // ステップごとのヒント使用回数
    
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
        print("🎓 Starting tutorial: \(tutorial.title)")
        print("🎓 TutorialProgress instance: \(ObjectIdentifier(self))")
        currentTutorial = tutorial
        currentStepIndex = 0
        isActive = true
        completedSteps.removeAll()
        print("🎓 Tutorial state - isActive: \(isActive), currentStepIndex: \(currentStepIndex)")
        
        // Force a SwiftUI update notification
        DispatchQueue.main.async {
            self.objectWillChange.send()
            print("🎓 ✅ Forced objectWillChange notification sent")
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
}