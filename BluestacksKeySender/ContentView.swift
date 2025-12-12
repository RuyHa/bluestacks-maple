import SwiftUI
import AppKit

struct ContentView: View {
    @StateObject private var detector = BluestacksDetector()
    @StateObject private var keySenderService = KeySenderService()
    @ObservedObject private var permissionManager = PermissionManager.shared
    
    @State private var selectedInstances: Set<Int> = []
    @State private var selectedKey: String = "t"
    @State private var interval: Double = 1.0
    @State private var useTimer: Bool = false
    @State private var endDate: Date = Date().addingTimeInterval(60) // 기본 1분 후
    @State private var durationMinutes: Double = 1.0
    @State private var autoFocus: Bool = true // 포커스 자동 전환 (기본값: 켜짐)
    let availableKeys = ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z", "space"]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // 헤더
            HStack {
                Text("블루스택 키 전송")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                // 자동화 권한 요청 버튼
                Button(action: {
                    // 자동화 권한 요청 시도
                    permissionManager.requestAutomationPermissionForBluestacks()
                    // 0.5초 후 시스템 설정 열기
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        permissionManager.openSystemPreferences()
                    }
                }) {
                    Image(systemName: "lock.shield")
                    Text("자동화 권한")
                }
                .buttonStyle(.bordered)
                .help("자동화 권한 요청 팝업을 표시하고 시스템 설정을 엽니다")
                
                Button(action: {
                    detector.refreshInstances()
                }) {
                    if detector.isRefreshing {
                        ProgressView()
                            .scaleEffect(0.7)
                    } else {
                        Image(systemName: "arrow.clockwise")
                    }
                    Text("새로고침")
                }
                .disabled(detector.isRefreshing)
            }
            .padding()
            
            Divider()
            
            // 블루스택 인스턴스 목록
            VStack(alignment: .leading, spacing: 10) {
                Text("블루스택 인스턴스")
                    .font(.headline)
                
                if detector.instances.isEmpty {
                    Text("실행 중인 블루스택이 없습니다.")
                        .foregroundColor(.secondary)
                        .padding()
                } else {
                    List(detector.instances) { instance in
                        HStack {
                            Toggle(isOn: Binding(
                                get: { selectedInstances.contains(instance.id) },
                                set: { isOn in
                                    if isOn {
                                        selectedInstances.insert(instance.id)
                                    } else {
                                        selectedInstances.remove(instance.id)
                                    }
                                }
                            )) {
                                VStack(alignment: .leading) {
                                    Text(instance.instanceName)
                                        .font(.body)
                                    Text("PID: \(instance.pid)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .frame(height: 200)
                }
            }
            .padding(.horizontal)
            
            Divider()
            
            // 설정
            VStack(alignment: .leading, spacing: 15) {
                Text("설정")
                    .font(.headline)
                
                // 키 선택
                HStack {
                    Text("키:")
                        .frame(width: 100, alignment: .trailing)
                    Picker("키 선택", selection: $selectedKey) {
                        ForEach(availableKeys, id: \.self) { key in
                            Text(key == "space" ? "Space" : key.uppercased())
                                .tag(key)
                        }
                    }
                    .frame(width: 150)
                }
                
                // 간격 설정
                HStack {
                    Text("간격:")
                        .frame(width: 100, alignment: .trailing)
                    Slider(value: $interval, in: 0.1...5.0, step: 0.1)
                    Text("\(interval, specifier: "%.1f")초")
                        .frame(width: 60)
                }
                
                // 타이머 설정
                HStack {
                    Toggle(isOn: $useTimer) {
                        Text("타이머 사용")
                    }
                    .frame(width: 100, alignment: .trailing)
                    
                    if useTimer {
                        HStack {
                            TextField("분", value: $durationMinutes, format: .number)
                                .frame(width: 60)
                            Text("분 후 자동 종료")
                        }
                    }
                }
                
                // 포커스 자동 전환 설정
                HStack {
                    Toggle(isOn: $autoFocus) {
                        Text("포커스 자동 전환")
                    }
                    .frame(width: 100, alignment: .trailing)
                    
                    if autoFocus {
                        Text("키 전송 시 블루스택으로 자동 포커스")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        Text("포커스 필요 (수동)")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            .padding(.horizontal)
            
            Divider()
            
            // 상태 및 제어
            VStack(spacing: 10) {
                if keySenderService.isRunning {
                    HStack {
                        Text("실행 중...")
                            .foregroundColor(.green)
                        Text("전송 횟수: \(keySenderService.currentCount)")
                            .foregroundColor(.secondary)
                    }
                }
                
                HStack {
                    if !keySenderService.isRunning {
                        Button(action: startSending) {
                            Text("시작")
                                .frame(minWidth: 100)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(selectedInstances.isEmpty)
                    } else {
                        Button(action: {
                            keySenderService.stop()
                        }) {
                            Text("중지")
                                .frame(minWidth: 100)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                    }
                }
            }
            .padding()
        }
        .frame(minWidth: 600, minHeight: 600)
        .onAppear {
            detector.refreshInstances()
        }
    }
    
    private func startSending() {
        let endDate = useTimer ? Date().addingTimeInterval(durationMinutes * 60) : nil
        
        keySenderService.start(
            instances: selectedInstances,
            key: selectedKey,
            interval: interval,
            endDate: endDate,
            autoFocus: autoFocus
        )
    }
}




