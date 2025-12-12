import Foundation

struct BluestacksInstance: Identifiable, Hashable {
    let id: Int // PID
    let pid: Int
    let instanceName: String
    
    var displayName: String {
        "\(instanceName) (PID: \(pid))"
    }
}




