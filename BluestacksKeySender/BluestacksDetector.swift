import Foundation

class BluestacksDetector: ObservableObject {
    @Published var instances: [BluestacksInstance] = []
    @Published var isRefreshing = false
    
    func refreshInstances() {
        // 이미 새로고침 중이면 무시
        if isRefreshing {
            return
        }
        
        isRefreshing = true
        
        // 백그라운드 스레드에서 실행
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else {
                DispatchQueue.main.async {
                    self?.isRefreshing = false
                }
                return
            }
            
            let foundInstances = self.findBluestacksInstances()
            
            // 메인 스레드에서 UI 업데이트
            DispatchQueue.main.async {
                self.instances = foundInstances
                self.isRefreshing = false
            }
        }
    }
    
    private func findBluestacksInstances() -> [BluestacksInstance] {
        var foundInstances: [BluestacksInstance] = []
        
        // 더 간단한 방법: shell 명령어 직접 실행
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = ["-c", "ps aux | grep -i 'BlueStacks.app.*--instance' | grep -v grep"]
        
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        
        do {
            try process.run()
            
            // 타임아웃 설정 (3초)
            let semaphore = DispatchSemaphore(value: 0)
            var timedOut = false
            
            DispatchQueue.global().asyncAfter(deadline: .now() + 3.0) {
                if process.isRunning {
                    timedOut = true
                    process.terminate()
                }
                semaphore.signal()
            }
            
            process.waitUntilExit()
            semaphore.wait()
            
            if timedOut {
                print("프로세스 타임아웃")
                return foundInstances
            }
            
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            guard let output = String(data: data, encoding: .utf8) else {
                return foundInstances
            }
            
            let lines = output.components(separatedBy: .newlines).filter { !$0.isEmpty }
            
            for line in lines {
                // 공백으로 분리
                let components = line.split(whereSeparator: { $0.isWhitespace })
                
                // ps aux 형식: USER PID %CPU %MEM ...
                // 두 번째 요소가 PID
                if components.count > 1 {
                    if let pid = Int(String(components[1])) {
                        // 인스턴스 이름 추출
                        if let instanceRange = line.range(of: "--instance ") {
                            let afterInstance = String(line[instanceRange.upperBound...])
                            let instanceNameParts = afterInstance.split(whereSeparator: { $0.isWhitespace })
                            let instanceName = instanceNameParts.first.map { String($0) } ?? "Unknown"
                            
                            let instance = BluestacksInstance(
                                id: pid,
                                pid: pid,
                                instanceName: instanceName
                            )
                            foundInstances.append(instance)
                        }
                    }
                }
            }
        } catch {
            print("프로세스 찾기 오류: \(error)")
        }
        
        return foundInstances
    }
}




