import Foundation
import AppKit
import ApplicationServices

class PermissionManager: ObservableObject {
    @Published var hasAccessibilityPermission = false
    @Published var hasAutomationPermission = false
    
    static let shared = PermissionManager()
    
    private init() {
        checkPermissions()
    }
    
    func checkPermissions() {
        hasAccessibilityPermission = checkAccessibilityPermission()
        hasAutomationPermission = checkAutomationPermission()
    }
    
    private func checkAccessibilityPermission() -> Bool {
        // Accessibility 권한 확인
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false]
        return AXIsProcessTrustedWithOptions(options as CFDictionary)
    }
    
    private func checkAutomationPermission() -> Bool {
        // 자동화 권한은 직접 확인할 수 없으므로
        // AppleScript를 시도하여 권한이 있는지 확인
        // 실제로는 키 전송 시도 시 시스템이 자동으로 요청함
        return true // 항상 true로 반환 (시스템이 자동 처리)
    }
    
    func requestAutomationPermission() {
        // AppleScript를 사용하여 System Events에 접근 시도
        // 이렇게 하면 시스템이 자동으로 자동화 권한 요청 팝업을 표시함
        let script = """
        tell application "System Events"
            get name of every process
        end tell
        """
        
        if let appleScript = NSAppleScript(source: script) {
            var error: NSDictionary?
            appleScript.executeAndReturnError(&error)
            
            // 에러가 발생해도 정상 (권한 요청이 표시됨)
            if error != nil {
                print("자동화 권한 요청 중...")
            }
        }
    }
    
    func requestAutomationPermissionForBluestacks() {
        // 블루스택에 대한 자동화 권한을 요청하기 위해
        // 실제 블루스택 애플리케이션에 접근 시도
        
        // 방법 1: 블루스택 애플리케이션에 직접 접근 시도 (가장 확실한 방법)
        let script1 = """
        tell application "BlueStacks"
            get name
        end tell
        """
        
        if let appleScript1 = NSAppleScript(source: script1) {
            var error1: NSDictionary?
            appleScript1.executeAndReturnError(&error1)
            // 에러가 발생하면 권한 요청 팝업이 표시됨
            if let error = error1 {
                print("블루스택 자동화 권한 요청 중...")
                print("에러: \(error)")
            }
        }
        
        // 방법 2: System Events를 통해 블루스택 프로세스 제어 시도
        let script2 = """
        tell application "System Events"
            tell process "BlueStacks"
                set frontmost to true
            end tell
        end tell
        """
        
        if let appleScript2 = NSAppleScript(source: script2) {
            var error2: NSDictionary?
            appleScript2.executeAndReturnError(&error2)
            if error2 != nil {
                print("블루스택 자동화 권한 요청 중 (방법 2)...")
            }
        }
        
        // 방법 3: 블루스택 창에 키보드 이벤트 전송 시도
        let script3 = """
        tell application "System Events"
            tell process "BlueStacks"
                keystroke "t"
            end tell
        end tell
        """
        
        if let appleScript3 = NSAppleScript(source: script3) {
            var error3: NSDictionary?
            appleScript3.executeAndReturnError(&error3)
            if error3 != nil {
                print("블루스택 자동화 권한 요청 중 (방법 3)...")
            }
        }
    }
    
    func openSystemPreferences() {
        // 시스템 설정의 자동화 페이지 열기
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation") {
            NSWorkspace.shared.open(url)
        }
    }
}




