# BluestacksKeySender - macOS GUI 앱

블루스택에 키 입력을 전달하는 macOS GUI 애플리케이션입니다.

## 기능

- ✅ 실행 중인 블루스택 인스턴스 자동 감지 및 목록 표시
- ✅ 체크박스로 다중 인스턴스 선택
- ✅ 타이머 기능 (지정한 시간 후 자동 종료)
- ✅ 키 선택 및 전송 간격 설정
- ✅ 실시간 전송 횟수 표시

## 빌드 방법

1. Xcode에서 프로젝트 열기:

   ```bash
   open BluestacksKeySender.xcodeproj
   ```

2. Xcode에서 빌드:
   - Product > Build (⌘B)
   - 또는 Product > Run (⌘R)로 실행

## 사용 전 필수 설정

**Accessibility 권한 부여:**

1. 시스템 설정 > 보안 및 개인 정보 보호 > 개인 정보 보호 > 접근성
2. BluestacksKeySender 앱을 허용 목록에 추가

## 사용법

1. 앱 실행
2. "새로고침" 버튼으로 블루스택 인스턴스 목록 업데이트
3. 전송할 인스턴스 선택 (체크박스)
4. 키와 간격 설정
5. 필요시 타이머 활성화 및 시간 설정
6. "시작" 버튼 클릭

## 요구사항

- macOS 13.0 이상
- Xcode 14.0 이상 (빌드용)
- Swift 5.0 이상




