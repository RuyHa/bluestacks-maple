import Foundation
import Combine

class KeySenderService: ObservableObject {
    @Published var isRunning = false
    @Published var currentCount = 0
    
    private var timer: Timer?
    private var endDate: Date?
    private let keySender = KeySender.shared
    private var selectedInstances: Set<Int> = []
    private var keyCode: UInt16?
    private var interval: TimeInterval = 1.0
    
    func start(
        instances: Set<Int>,
        key: String,
        interval: TimeInterval,
        endDate: Date?
    ) {
        guard let code = keySender.getKeyCode(for: key) else {
            print("지원하지 않는 키: \(key)")
            return
        }
        
        self.selectedInstances = instances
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
            
            // 선택된 모든 인스턴스에 키 전송
            for pid in self.selectedInstances {
                if let keyCode = self.keyCode {
                    self.keySender.sendKeyPress(to: pid_t(pid), keyCode: keyCode)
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
