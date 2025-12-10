import SwiftUI

struct ContentView: View {
    @StateObject private var detector = BluestacksDetector()
    @StateObject private var keySenderService = KeySenderService()
    
    @State private var selectedInstances: Set<Int> = []
    @State private var selectedKey: String = "t"
    @State private var interval: Double = 1.0
    @State private var useTimer: Bool = false
    @State private var endDate: Date = Date().addingTimeInterval(60) // 기본 1분 후
    @State private var durationMinutes: Double = 1.0
    
    let availableKeys = ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z", "space"]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // 헤더
            HStack {
                Text("블루스택 키 전송")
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
            endDate: endDate
        )
    }
}
