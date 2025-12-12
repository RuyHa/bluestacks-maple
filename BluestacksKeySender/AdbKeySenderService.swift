import Foundation
import Combine

class AdbKeySenderService: ObservableObject {
    @Published var isRunning = false
    @Published var currentCount = 0
    
    private var timer: Timer?
    private var endDate: Date?
    private let keySender = AdbKeySender.shared
    private var selectedSerials: [String] = []
    private var keyCode: Int?
    private var interval: TimeInterval = 1.0
    
    func start(
        serials: [String],
        key: String,
        interval: TimeInterval,
        endDate: Date?
    ) {
        guard let code = keySender.getKeyCode(for: key) else {
            print("지원하지 않는 키: \(key)")
            return
        }
        
        self.selectedSerials = serials
        self.keyCode = code
        self.interval = interval
        self.endDate = endDate
        self.isRunning = true
        self.currentCount = 0
        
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
            
            // 백그라운드 스레드에서 키 전송
            DispatchQueue.global(qos: .userInitiated).async {
                for serial in self.selectedSerials {
                    if let keyCode = self.keyCode {
                        // adb는 포커스 필요 없음!
                        self.keySender.sendKeyPress(to: serial, keyCode: keyCode)
                    }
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
