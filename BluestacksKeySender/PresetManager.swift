import Foundation

struct Preset {
    let name: String
    let description: String
    let taps: [TapConfig]
}

class PresetManager {
    static let shared = PresetManager()
    
    private var presets: [Preset] = []
    
    init() {
        loadPresets()
    }
    
    func getPresets() -> [Preset] {
        return presets
    }
    
    private func loadPresets() {
        // 게임 컨트롤 설정에서 프리셋 자동 생성
        if let configPath = GameControlParser.findConfigFile(for: "com.nexon.ma") {
            let keyToTaps = GameControlParser.parseConfig(from: configPath)
            
            // "T" 키를 "파퀘돌이" 프리셋으로 변환
            if let tTaps = keyToTaps["T"], !tTaps.isEmpty {
                let farmingPreset = Preset(
                    name: "파퀘돌이",
                    description: "메이플스토리 파티퀘스트 자동 사냥 (T키 좌표)",
                    taps: tTaps
                )
                presets.append(farmingPreset)
            }
            
            // 나중에 다른 프리셋 추가 가능
            // if let spaceTaps = keyToTaps["SPACE"] {
            //     let jumpPreset = Preset(name: "점프 공격", description: "...", taps: spaceTaps)
            //     presets.append(jumpPreset)
            // }
        }
        
        // 프리셋이 없으면 기본 프리셋 추가 (Fallback)
        if presets.isEmpty {
            let defaultPreset = Preset(
                name: "기본",
                description: "기본 설정 없음",
                taps: []
            )
            presets.append(defaultPreset)
        }
    }
    
    func getPreset(named name: String) -> Preset? {
        return presets.first { $0.name == name }
    }
}
