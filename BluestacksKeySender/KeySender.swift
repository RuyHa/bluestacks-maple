import Foundation
import AppKit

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
        guard let event = CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: keyDown) else {
            return false
        }
        
        event.postToPid(pid)
        return true
    }
    
    func sendKeyPress(to pid: pid_t, keyCode: UInt16) {
        sendKey(to: pid, keyCode: keyCode, keyDown: true)
        usleep(50000) // 0.05초 대기
        sendKey(to: pid, keyCode: keyCode, keyDown: false)
    }
}
