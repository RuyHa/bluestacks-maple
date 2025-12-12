import Foundation

struct TapConfig: Codable {
    let x: Double
    let y: Double
    let key: String
    let count: Int?
    let delay: Int?
    let repeatUntilKeyUp: Bool?
    
    enum CodingKeys: String, CodingKey {
        case x = "X"
        case y = "Y"
        case key = "Key"
        case count = "Count"
        case delay = "Delay"
        case repeatUntilKeyUp = "RepeatUntilKeyUp"
    }
    
    // 퍼센트 좌표를 픽셀로 변환
    func toPixelCoordinates(width: Int, height: Int) -> (x: Int, y: Int) {
        let pixelX = Int(x * Double(width) / 100.0)
        let pixelY = Int(y * Double(height) / 100.0)
        return (pixelX, pixelY)
    }
}

struct GameControl: Codable {
    let type: String
    let x: Double?
    let y: Double?
    let key: String?
    let count: Int?
    let delay: Int?
    let repeatUntilKeyUp: Bool?
    
    enum CodingKeys: String, CodingKey {
        case type = "Type"
        case x = "X"
        case y = "Y"
        case key = "Key"
        case count = "Count"
        case delay = "Delay"
        case repeatUntilKeyUp = "RepeatUntilKeyUp"
    }
    
    func toTapConfig() -> TapConfig? {
        guard let x = x, let y = y, let key = key, !key.isEmpty else {
            return nil
        }
        return TapConfig(
            x: x,
            y: y,
            key: key,
            count: count,
            delay: delay,
            repeatUntilKeyUp: repeatUntilKeyUp
        )
    }
}

struct ControlScheme: Codable {
    let name: String
    let selected: Bool
    let gameControls: [GameControl]
    
    enum CodingKeys: String, CodingKey {
        case name = "Name"
        case selected = "Selected"
        case gameControls = "GameControls"
    }
}

struct GameControlConfig: Codable {
    let controlSchemes: [ControlScheme]
    
    enum CodingKeys: String, CodingKey {
        case controlSchemes = "ControlSchemes"
    }
}

class GameControlParser {
    static func parseConfig(from filePath: String) -> [String: [TapConfig]] {
        var keyToTaps: [String: [TapConfig]] = [:]
        
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: filePath)),
              let config = try? JSONDecoder().decode(GameControlConfig.self, from: data) else {
            print("설정 파일 파싱 실패: \(filePath)")
            return keyToTaps
        }
        
        // 선택된 스킴 찾기
        guard let selectedScheme = config.controlSchemes.first(where: { $0.selected }) else {
            print("선택된 컨트롤 스킴이 없습니다")
            return keyToTaps
        }
        
        // 게임 컨트롤에서 키-좌표 매핑 추출
        for control in selectedScheme.gameControls {
            if control.type == "Tap" || control.type == "TapRepeat" {
                if let tapConfig = control.toTapConfig() {
                    let normalizedKey = tapConfig.key.uppercased()
                    if keyToTaps[normalizedKey] == nil {
                        keyToTaps[normalizedKey] = []
                    }
                    keyToTaps[normalizedKey]?.append(tapConfig)
                }
            }
        }
        
        return keyToTaps
    }
    
    static func findConfigFile(for packageName: String) -> String? {
        let basePath = "/Users/Shared/Library/Application Support/BlueStacks/Engine/UserData/InputMapper"
        
        // UserFiles 폴더 먼저 확인 (사용자 커스텀 설정)
        let userFilePath = "\(basePath)/UserFiles/\(packageName).cfg"
        if FileManager.default.fileExists(atPath: userFilePath) {
            return userFilePath
        }
        
        // 기본 폴더 확인
        let defaultFilePath = "\(basePath)/\(packageName).cfg"
        if FileManager.default.fileExists(atPath: defaultFilePath) {
            return defaultFilePath
        }
        
        return nil
    }
}
