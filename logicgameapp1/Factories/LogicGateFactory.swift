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

// MARK: - ファクトリーレジストリ（将来の拡張用）

class LogicGateFactoryRegistry {
    static let shared = LogicGateFactoryRegistry()
    
    private var factories: [String: LogicGateFactory] = [:]
    private let defaultFactory = DefaultLogicGateFactory()
    
    private init() {
        register(factory: defaultFactory, for: "default")
    }
    
    func register(factory: LogicGateFactory, for key: String) {
        factories[key] = factory
    }
    
    func factory(for key: String = "default") -> LogicGateFactory {
        return factories[key] ?? defaultFactory
    }
    
    func availableFactoryKeys() -> [String] {
        return Array(factories.keys)
    }
}