import Foundation
import AppKit
import ApplicationServices

class KeySender {
    static let shared = KeySender()
    
    private let keyCodeMap: [String: UInt16] = [
        "a": 0, "b": 11, "c": 8, "d": 2, "e": 14, "f": 3, "g": 5,
        "h": 4, "i": 34, "j": 38, "k": 40, "l": 37, "m": 46, "n": 45,
        "o": 31, "p": 35, "q": 12, "r": 15, "s": 1, "t": 17, "u": 32,
        "v": 9, "w": 13, "x": 7, "y": 16, "z": 6,
        "0": 29, "1": 18, "2": 19, "3": 20, "4": 21,
        "5": 23, "6": 22, "7": 26, "8": 28, "9": 25,
        "space": 49
    ]
    
    func getKeyCode(for key: String) -> UInt16? {
        return keyCodeMap[key.lowercased()]
    }
    
    func sendKey(to pid: pid_t, keyCode: UInt16, keyDown: Bool) -> Bool {
        // Python의 CGEventCreateKeyboardEvent와 동일하게 nil 소스 사용
        guard let event = CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: keyDown) else {
            return false
        }
        
        // CGEventPostToPid 사용
        // 참고: macOS 보안 정책으로 인해 포커스가 없으면 작동하지 않을 수 있음
        // 하지만 Python 버전과 동일한 방식이므로 동일하게 작동해야 함
        event.postToPid(pid)
        
        // 추가: 이벤트가 제대로 전달되었는지 확인하기 위해 약간의 딜레이
        // (필요시 주석 해제)
        // usleep(1000)
        
        return true
    }
    
    func sendKeyPress(to pid: pid_t, keyCode: UInt16) {
        // 키다운
        _ = sendKey(to: pid, keyCode: keyCode, keyDown: true)
        
        // Python 버전과 동일한 딜레이 (0.05초)
        usleep(50000)
        
        // 키업
        _ = sendKey(to: pid, keyCode: keyCode, keyDown: false)
    }
    
    // 포커스 자동 전환 기능
    func sendKeyPressWithFocus(to pid: pid_t, keyCode: UInt16) -> Bool {
        var currentApp: NSRunningApplication?
        var bluestacksApp: NSRunningApplication?
        
        // 메인 스레드에서 앱 정보 가져오기
        DispatchQueue.main.sync {
            currentApp = NSWorkspace.shared.frontmostApplication
            bluestacksApp = self.findRunningApp(byPID: pid)
        }
        
        guard let blueApp = bluestacksApp else {
            // 앱을 찾지 못하면 그냥 키 전송 시도
            sendKeyPress(to: pid, keyCode: keyCode)
            return false
        }
        
        // 블루스택에 포커스 (메인 스레드)
        DispatchQueue.main.sync {
            blueApp.activate(options: .activateIgnoringOtherApps)
        }
        
        // 포커스가 전환될 때까지 대기
        usleep(150000) // 0.15초
        
        // 키 전송
        sendKeyPress(to: pid, keyCode: keyCode)
        
        // 원래 앱으로 복귀
        usleep(100000) // 0.1초
        
        if let originalApp = currentApp {
            DispatchQueue.main.sync {
                originalApp.activate(options: .activateIgnoringOtherApps)
            }
        }
        
        return true
    }
    
    private func findRunningApp(byPID pid: pid_t) -> NSRunningApplication? {
        return NSWorkspace.shared.runningApplications.first { $0.processIdentifier == pid }
    }
}




