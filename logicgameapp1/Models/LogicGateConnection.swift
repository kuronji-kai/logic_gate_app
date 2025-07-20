import Foundation

struct LogicGateConnection: Identifiable, Codable {
    let id: UUID
    let fromNodeId: UUID
    let toNodeId: UUID
    let toInputIndex: Int
    let fromOutputIndex: Int // 複数出力に対応
    
    init(id: UUID = UUID(), fromNodeId: UUID, toNodeId: UUID, toInputIndex: Int, fromOutputIndex: Int = 0) {
        self.id = id
        self.fromNodeId = fromNodeId
        self.toNodeId = toNodeId
        self.toInputIndex = toInputIndex
        self.fromOutputIndex = fromOutputIndex
    }
}

extension LogicGateConnection: Equatable {
    static func == (lhs: LogicGateConnection, rhs: LogicGateConnection) -> Bool {
        return lhs.fromNodeId == rhs.fromNodeId &&
               lhs.toNodeId == rhs.toNodeId &&
               lhs.toInputIndex == rhs.toInputIndex &&
               lhs.fromOutputIndex == rhs.fromOutputIndex
    }
}