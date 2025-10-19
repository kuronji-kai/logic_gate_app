import Foundation
import CoreGraphics

/**
 * 論理ゲートノードを表すモデル
 *
 * ビジネスドメインモデルとして、論理ゲートの状態と位置情報を保持します。
 * 不変性を重視し、状態変更はコピーによって行います。
 */
struct LogicGateNode: Identifiable, Codable {
    let id: UUID
    var type: LogicGateType
    var position: CGPoint
    var state: Bool
    var isSelected: Bool
    var name: String  // ノードの名前（ユーザーが編集可能）

    /**
     * LogicGateNodeの初期化
     *
     * - Parameter id: ノードの一意識別子（デフォルトは新規UUID）
     * - Parameter type: 論理ゲートの種類
     * - Parameter position: キャンバス上の位置
     * - Parameter state: 論理状態（デフォルトはfalse）
     * - Parameter name: ノードの名前（デフォルトはゲート種類名）
     */
    init(id: UUID = UUID(), type: LogicGateType, position: CGPoint, state: Bool = false, name: String? = nil) {
        self.id = id
        self.type = type
        self.position = position
        self.state = state
        self.isSelected = false
        self.name = name ?? type.rawValue  // 名前が指定されない場合はゲート種類名を使用
    }
    
    var inputSlotPositions: [CGPoint] {
        let baseX = position.x - 25
        let inputCount = type.inputCount
        
        if inputCount == 0 {
            return []
        } else if inputCount == 1 {
            return [CGPoint(x: baseX, y: position.y)]
        } else {
            // 4入力対応：スロット間隔を調整
            let spacing: CGFloat = inputCount <= 2 ? 20 : 15
            let startY = position.y - spacing * CGFloat(inputCount - 1) / 2
            return (0..<inputCount).map { index in
                CGPoint(x: baseX, y: startY + CGFloat(index) * spacing)
            }
        }
    }
    
    var outputSlotPosition: CGPoint? {
        return type.outputCount > 0 ? CGPoint(x: position.x + 25, y: position.y) : nil
    }
    
    // 複数出力に対応（将来の拡張用）
    var outputSlotPositions: [CGPoint] {
        let outputCount = type.outputCount
        if outputCount == 0 {
            return []
        } else if outputCount == 1 {
            return [CGPoint(x: position.x + 25, y: position.y)]
        } else {
            // 複数出力の場合の位置計算（現在は1つのみ）
            let spacing: CGFloat = 20
            let startY = position.y - spacing * CGFloat(outputCount - 1) / 2
            return (0..<outputCount).map { index in
                CGPoint(x: position.x + 25, y: startY + CGFloat(index) * spacing)
            }
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, type, position, state, name
    }

    /**
     * エンコード処理
     *
     * 永続化のためにノード情報をエンコードします。
     * isSelectedは一時的な状態なので保存しません。
     */
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(type, forKey: .type)
        try container.encode(position, forKey: .position)
        try container.encode(state, forKey: .state)
        try container.encode(name, forKey: .name)
    }

    /**
     * デコード処理
     *
     * 永続化されたデータからノードを復元します。
     * 後方互換性のため、nameが存在しない場合はゲート種類名を使用します。
     */
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        type = try container.decode(LogicGateType.self, forKey: .type)
        position = try container.decode(CGPoint.self, forKey: .position)
        state = try container.decode(Bool.self, forKey: .state)
        // 後方互換性：nameが存在しない場合はゲート種類名を使用
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? type.rawValue
        isSelected = false
    }
}