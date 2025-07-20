import Foundation

enum LogicGateType: String, CaseIterable, Codable {
    case input = "INPUT"
    case output = "OUTPUT"
    case and = "AND"
    case or = "OR"
    case not = "NOT"
    case nand = "NAND"
    case nor = "NOR"
    case xor = "XOR"
    
    var displayName: String {
        switch self {
        case .input:
            return "入力"
        case .output:
            return "出力"
        case .and:
            return "AND"
        case .or:
            return "OR"
        case .not:
            return "NOT"
        case .nand:
            return "NAND"
        case .nor:
            return "NOR"
        case .xor:
            return "XOR"
        }
    }
    
    var inputCount: Int {
        switch self {
        case .input:
            return 0
        case .output:
            return 4  // 複雑な回路対応のため4入力に拡張
        case .and, .or, .nand, .nor, .xor:
            return 4  // 複雑な回路対応のため4入力に拡張
        case .not:
            return 1  // NOTゲートは1入力のまま
        }
    }
    
    var outputCount: Int {
        switch self {
        case .input:
            return 1
        case .output:
            return 0
        case .and, .or, .not, .nand, .nor, .xor:
            return 1
        }
    }
    
    func calculate(inputs: [Bool]) -> Bool? {
        switch self {
        case .input:
            return nil
        case .output:
            // 出力ノード: 複数入力をORで結合（いずれかがtrueなら点灯）
            return inputs.isEmpty ? false : inputs.contains(true)
        case .and:
            // ANDゲート: 接続されたすべての入力がtrueの場合のみtrue
            return inputs.isEmpty ? false : inputs.allSatisfy { $0 }
        case .or:
            // ORゲート: 接続されたいずれかの入力がtrueならtrue
            return inputs.isEmpty ? false : inputs.contains(true)
        case .not:
            return inputs.first.map { !$0 }
        case .nand:
            // NANDゲート: ANDの逆（接続されたすべてがtrueの場合のみfalse）
            return inputs.isEmpty ? true : !inputs.allSatisfy { $0 }
        case .nor:
            // NORゲート: ORの逆（接続されたすべてがfalseの場合のみtrue）
            return inputs.isEmpty ? true : !inputs.contains(true)
        case .xor:
            // XORゲート: 接続された入力のうち奇数個がtrueの場合true
            return inputs.filter { $0 }.count % 2 == 1
        }
    }
}