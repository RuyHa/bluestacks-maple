import Foundation

class AdbKeySender {
    static let shared = AdbKeySender()
    
    private let adbPath = "/Users/ruyha/Library/Android/sdk/platform-tools/adb"
    
    // 키 코드 매핑 (Android KeyEvent)
    private let keyCodeMap: [String: Int] = [
        "a": 29, "b": 30, "c": 31, "d": 32, "e": 33, "f": 34, "g": 35,
        "h": 36, "i": 37, "j": 38, "k": 39, "l": 40, "m": 41, "n": 42,
        "o": 43, "p": 44, "q": 45, "r": 46, "s": 47, "t": 48, "u": 49,
        "v": 50, "w": 51, "x": 52, "y": 53, "z": 54,
        "0": 7, "1": 8, "2": 9, "3": 10, "4": 11,
        "5": 12, "6": 13, "7": 14, "8": 15, "9": 16,
        "space": 62
    ]
    
    func getKeyCode(for key: String) -> Int? {
        return keyCodeMap[key.lowercased()]
    }
    
    func sendKey(to serial: String, keyCode: Int) -> Bool {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: adbPath)
        process.arguments = ["-s", serial, "shell", "input", "keyevent", "\(keyCode)"]
        
        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe
        
        do {
            try process.run()
            
            // 데이터 읽고 파이프 닫기
            let outputHandle = outputPipe.fileHandleForReading
            _ = outputHandle.readDataToEndOfFile()
            try? outputHandle.close()
            try? errorPipe.fileHandleForReading.close()
            
            process.waitUntilExit()
            return process.terminationStatus == 0
        } catch {
            print("adb 키 전송 오류: \(error)")
            return false
        }
    }
    
    func sendKeyPress(to serial: String, keyCode: Int) {
        // adb shell input keyevent는 한 번에 keydown + keyup을 처리
        _ = sendKey(to: serial, keyCode: keyCode)
    }
    
    // 좌표 탭 (게임 컨트롤 방식)
    func sendTap(to serial: String, x: Int, y: Int) -> Bool {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: adbPath)
        process.arguments = ["-s", serial, "shell", "input", "tap", "\(x)", "\(y)"]
        
        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe
        
        do {
            try process.run()
            
            let outputHandle = outputPipe.fileHandleForReading
            _ = outputHandle.readDataToEndOfFile()
            try? outputHandle.close()
            try? errorPipe.fileHandleForReading.close()
            
            process.waitUntilExit()
            return process.terminationStatus == 0
        } catch {
            print("adb 탭 전송 오류: \(error)")
            return false
        }
    }
    
    // 다중 좌표 탭 (게임 컨트롤 완전 재현)
    func sendMultipleTaps(to serial: String, taps: [TapConfig], width: Int, height: Int) {
        for tap in taps {
            let (x, y) = tap.toPixelCoordinates(width: width, height: height)
            
            if let count = tap.count, let delay = tap.delay {
                // TapRepeat: 지정된 횟수만큼 반복
                for _ in 0..<count {
                    _ = sendTap(to: serial, x: x, y: y)
                    usleep(UInt32(delay * 1000)) // ms를 μs로 변환
                }
            } else {
                // 일반 Tap: 한 번만 클릭
                _ = sendTap(to: serial, x: x, y: y)
            }
        }
    }
}
