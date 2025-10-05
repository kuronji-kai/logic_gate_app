import Foundation
import CoreGraphics

protocol LogicGateFactory {
    func createStrategy(for gateType: LogicGateType) -> LogicGateStrategy
    func createNode(type: LogicGateType, at position: CGPoint) -> LogicGateNode
    func supportedGateTypes() -> [LogicGateType]
}

class DefaultLogicGateFactory: LogicGateFactory {
    private let strategies: [LogicGateType: LogicGateStrategy]
    
    init() {
        self.strategies = [
            .input: InputGateStrategy(),
            .output: OutputGateStrategy(),
            .and: AndGateStrategy(),
            .or: OrGateStrategy(),
            .not: NotGateStrategy(),
            .nand: NandGateStrategy(),
            .nor: NorGateStrategy(),
            .xor: XorGateStrategy()
        ]
    }
    
    func createStrategy(for gateType: LogicGateType) -> LogicGateStrategy {
        guard let strategy = strategies[gateType] else {
            fatalError("Unsupported gate type: \(gateType)")
        }
        return strategy
    }
    
    func createNode(type: LogicGateType, at position: CGPoint) -> LogicGateNode {
        return LogicGateNode(type: type, position: position)
    }
    
    func supportedGateTypes() -> [LogicGateType] {
        return Array(strategies.keys).sorted { $0.rawValue < $1.rawValue }
    }
}