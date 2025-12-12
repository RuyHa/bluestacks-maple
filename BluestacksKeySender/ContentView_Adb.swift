import SwiftUI

struct ContentView_Adb: View {
    @StateObject private var detector = AdbBluestacksDetector()
    @StateObject private var keySenderService = AdbKeySenderService()
    
    @State private var selectedInstances: Set<Int> = []
    @State private var selectedKey: String = "t"
    @State private var interval: Double = 1.0
    @State private var useTimer: Bool = false
    @State private var endDate: Date = Date().addingTimeInterval(60)
    @State private var durationMinutes: Double = 1.0
    
    let availableKeys = ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z", "space"]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // 헤더
            HStack {
                Text("블루스택 키 전송 (ADB)")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button(action: {
                    detector.refreshInstances()
                }) {
                    if detector.isRefreshing {
                        ProgressView()
                            .scaleEffect(0.7)
                    } else {
                        Image(systemName: "arrow.clockwise")
                        Text("새로고침")
                    }
                }
                .disabled(detector.isRefreshing)
            }
            .padding(.horizontal)
            
            Divider()
            
            // 인스턴스 목록
            VStack(alignment: .leading, spacing: 10) {
                Text("블루스택 인스턴스:")
                    .font(.headline)
                
                if detector.instances.isEmpty {
                    Text("인스턴스를 찾을 수 없습니다. 새로고침을 눌러주세요.")
                        .foregroundColor(.secondary)
                        .padding()
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(detector.instances) { instance in
                                HStack {
                                    Toggle(isOn: Binding(
                                        get: { selectedInstances.contains(instance.id) },
                                        set: { isSelected in
                                            if isSelected {
                                                selectedInstances.insert(instance.id)
                                            } else {
                                                selectedInstances.remove(instance.id)
                                            }
                                        }
                                    )) {
                                        Text(instance.displayName)
                                    }
                                    .toggleStyle(.checkbox)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .frame(maxHeight: 150)
                }
            }
            .padding(.horizontal)
            
            Divider()
            
            // 설정
            VStack(alignment: .leading, spacing: 15) {
                Text("설정:")
                    .font(.headline)
                
                // 키 선택
                HStack {
                    Text("키:")
                        .frame(width: 100, alignment: .trailing)
                    Picker("", selection: $selectedKey) {
                        ForEach(availableKeys, id: \.self) { key in
                            Text(key.uppercased()).tag(key)
                        }
                    }
                    .frame(width: 100)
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
                
                // ADB 방식 안내
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundColor(.blue)
                    Text("ADB 방식: 포커스 없이도 작동합니다")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal)
            
            Divider()
            
            // 상태 및 제어
            VStack(spacing: 15) {
                if keySenderService.isRunning {
                    HStack {
                        Text("실행 중...")
                            .foregroundColor(.green)
                        Spacer()
                        Text("전송 횟수: \(keySenderService.currentCount)")
                            .foregroundColor(.secondary)
                    }
                    
                    Button(action: {
                        keySenderService.stop()
                    }) {
                        HStack {
                            Image(systemName: "stop.fill")
                            Text("중지")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                } else {
                    Button(action: {
                        startSending()
                    }) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("시작")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(selectedInstances.isEmpty)
                }
            }
            .padding(.horizontal)
        }
        .padding()
        .frame(width: 500, height: 600)
        .onAppear {
            detector.refreshInstances()
        }
    }
    
    private func startSending() {
        let endDate = useTimer ? Date().addingTimeInterval(durationMinutes * 60) : nil
        
        // ID를 serial로 변환
        let serials = selectedInstances.compactMap { id in
            detector.getSerial(forId: id)
        }
        
        keySenderService.start(
            serials: serials,
            key: selectedKey,
            interval: interval,
            endDate: endDate
        )
    }
}
