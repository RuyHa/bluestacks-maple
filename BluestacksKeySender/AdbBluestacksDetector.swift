import Foundation

class AdbBluestacksDetector: ObservableObject {
    @Published var instances: [BluestacksInstance] = []
    @Published var isRefreshing = false
    
    private let adbPath = "/Users/ruyha/Library/Android/sdk/platform-tools/adb"
    
    func refreshInstances() {
        if isRefreshing {
            return
        }
        
        isRefreshing = true
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else {
                DispatchQueue.main.async {
                    self?.isRefreshing = false
                }
                return
            }
            
            let foundInstances = self.findAdbDevices()
            
            DispatchQueue.main.async {
                self.instances = foundInstances
                self.isRefreshing = false
            }
        }
    }
    
    private func findAdbDevices() -> [BluestacksInstance] {
        var foundInstances: [BluestacksInstance] = []
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: adbPath)
        process.arguments = ["devices"]
        
        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe
        
        do {
            try process.run()
            
            let outputHandle = outputPipe.fileHandleForReading
            let data = outputHandle.readDataToEndOfFile()
            try? outputHandle.close()
            try? errorPipe.fileHandleForReading.close()
            
            process.waitUntilExit()
            
            guard let output = String(data: data, encoding: .utf8) else {
                return foundInstances
            }
            
            let lines = output.components(separatedBy: .newlines)
            
            for line in lines {
                // "emulator-5554	device" 형식
                if line.contains("device") && line.contains("emulator") {
                    let parts = line.split(whereSeparator: { $0.isWhitespace || $0 == "\t" })
                    if parts.count >= 2 {
                        let serial = String(parts[0])
                        
                        // 블루스택 인스턴스 이름 가져오기 (ps aux와 매칭)
                        let instanceName = getInstanceNameForSerial(serial)
                        
                        // serial을 해시해서 고유 ID 생성
                        let id = serial.hashValue
                        
                        let instance = BluestacksInstance(
                            id: id,
                            pid: id,
                            instanceName: "\(instanceName) (\(serial))"
                        )
                        foundInstances.append(instance)
                    }
                }
            }
        } catch {
            print("adb devices 오류: \(error)")
        }
        
        return foundInstances
    }
    
    private func getInstanceNameForSerial(_ serial: String) -> String {
        // adb 포트 추출 (emulator-5554 -> 5554)
        let portStr = serial.replacingOccurrences(of: "emulator-", with: "")
        
        // ps aux로 블루스택 인스턴스 이름 찾기
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = ["-c", "ps aux | grep -i 'BlueStacks.app.*--instance' | grep -v grep"]
        
        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe
        
        do {
            try process.run()
            
            let outputHandle = outputPipe.fileHandleForReading
            let data = outputHandle.readDataToEndOfFile()
            try? outputHandle.close()
            try? errorPipe.fileHandleForReading.close()
            
            process.waitUntilExit()
            
            guard let output = String(data: data, encoding: .utf8) else {
                return serial
            }
            
            let lines = output.components(separatedBy: .newlines).filter { !$0.isEmpty }
            
            // 포트 번호가 5554면 첫 번째, 5574면 두 번째 등으로 매핑
            let index = (Int(portStr) ?? 5554 - 5554) / 20
            
            if index >= 0 && index < lines.count {
                let line = lines[index]
                if let range = line.range(of: "--instance ") {
                    let afterInstance = String(line[range.upperBound...])
                    let parts = afterInstance.split(whereSeparator: { $0.isWhitespace })
                    if let name = parts.first {
                        return String(name)
                    }
                }
            }
        } catch {
            print("인스턴스 이름 찾기 오류: \(error)")
        }
        
        return serial
    }
    
    func getSerial(forId id: Int) -> String? {
        return instances.first { $0.id == id }?.instanceName.components(separatedBy: "(").last?.replacingOccurrences(of: ")", with: "")
    }
}
