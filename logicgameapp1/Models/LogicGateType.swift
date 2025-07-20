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
        return LogicGateFactoryRegistry.shared.factory().createStrategy(for: self).displayName
    }
    
    var inputCount: Int {
        return LogicGateFactoryRegistry.shared.factory().createStrategy(for: self).inputCount
    }
    
    var outputCount: Int {
        return LogicGateFactoryRegistry.shared.factory().createStrategy(for: self).outputCount
    }
    
    func calculate(inputs: [Bool]) -> Bool? {
        return LogicGateFactoryRegistry.shared.factory().createStrategy(for: self).calculate(inputs: inputs)
    }
}