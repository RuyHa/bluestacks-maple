import Foundation
import Combine

class AdbKeySenderService: ObservableObject {
    @Published var isRunning = false
    @Published var currentCount = 0
    
    private var timer: Timer?
    private var endDate: Date?
    private let keySender = AdbKeySender.shared
    private var selectedSerials: [String] = []
    private var interval: TimeInterval = 1.0
    private var selectedPreset: Preset?
    private let screenWidth = 2560
    private let screenHeight = 1440
    
    func start(
        serials: [String],
        presetName: String,
        interval: TimeInterval,
        endDate: Date?
    ) {
        // 프리셋 로드
        guard let preset = PresetManager.shared.getPreset(named: presetName) else {
            print("프리셋을 찾을 수 없습니다: \(presetName)")
            return
        }
        
        if preset.taps.isEmpty {
            print("프리셋에 좌표가 없습니다: \(presetName)")
            return
        }
        
        self.selectedSerials = serials
        self.selectedPreset = preset
        self.interval = interval
        self.endDate = endDate
        self.isRunning = true
        self.currentCount = 0
        
        print("프리셋 '\(preset.name)' 시작: \(preset.taps.count)개 좌표")
        
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            // 종료 시간 확인
            if let endDate = self.endDate, Date() >= endDate {
                self.stop()
                return
            }
            
            // 백그라운드 스레드에서 좌표 클릭
            DispatchQueue.global(qos: .userInitiated).async {
                guard let preset = self.selectedPreset else { return }
                
                for serial in self.selectedSerials {
                    // 프리셋의 모든 좌표 클릭
                    self.keySender.sendMultipleTaps(
                        to: serial,
                        taps: preset.taps,
                        width: self.screenWidth,
                        height: self.screenHeight
                    )
                }
            }
            
            self.currentCount += 1
        }
    }
    
    func stop() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        endDate = nil
    }
}
