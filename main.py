"""블루스택에 키 입력을 전달하는 메인 스크립트"""
import time
import sys
from Quartz import CGEventCreateKeyboardEvent, CGEventPostToPid, kCGEventKeyDown, kCGEventKeyUp
from utils import find_bluestacks_pid, get_key_code, list_bluestacks_instances


def send_key_to_bluestacks(pid, key_code, key_down=True):
    """
    블루스택에 키 이벤트를 전달합니다.

    Args:
        pid (int): 블루스택 프로세스 ID
        key_code (int): 키 코드
        key_down (bool): True면 키다운, False면 키업
    """
    if pid is None or key_code is None:
        return False

    try:
        event = CGEventCreateKeyboardEvent(None, key_code, key_down)
        CGEventPostToPid(pid, event)
        return True
    except Exception as e:
        print(f"키 전송 오류: {e}")
        return False


def send_key_hold(pid, key_code, duration=None):
    """
    키를 누른 상태로 유지합니다.

    Args:
        pid (int): 블루스택 프로세스 ID
        key_code (int): 키 코드
        duration (float): 유지 시간(초), None이면 무한정
    """
    if not send_key_to_bluestacks(pid, key_code, key_down=True):
        return

    if duration is None:
        # 무한정 유지
        try:
            while True:
                time.sleep(0.1)
        except KeyboardInterrupt:
            send_key_to_bluestacks(pid, key_code, key_down=False)
    else:
        time.sleep(duration)
        send_key_to_bluestacks(pid, key_code, key_down=False)


def send_key_periodic(pid, key_code, interval=1.0):
    """
    주기적으로 키를 누릅니다.

    Args:
        pid (int): 블루스택 프로세스 ID
        key_code (int): 키 코드
        interval (float): 키 입력 간격(초)
    """
    count = 0
    try:
        while True:
            count += 1
            # 키다운
            if send_key_to_bluestacks(pid, key_code, key_down=True):
                print(f"[{count}] 키 입력 전송: 키다운", flush=True)
            time.sleep(0.05)  # 짧은 딜레이
            # 키업
            if send_key_to_bluestacks(pid, key_code, key_down=False):
                print(f"[{count}] 키 입력 전송: 키업", flush=True)
            time.sleep(interval)
    except KeyboardInterrupt:
        print("\n종료합니다.")


def main():
    """메인 함수"""
    # 블루스택 PID 찾기 (Tiramisu64_2 인스턴스, PID 814)
    print("블루스택 프로세스를 찾는 중...")

    # 실행 중인 인스턴스 목록 표시
    instances = list_bluestacks_instances()
    if instances:
        print("실행 중인 블루스택 인스턴스:")
        for pid, instance_name in instances:
            print(f"  - PID {pid}: {instance_name}")
        print()

    # Tiramisu64_2 인스턴스 찾기 (PID 814)
    pid = find_bluestacks_pid(instance_name='Tiramisu64_2')

    if pid is None:
        print("오류: Tiramisu64_2 인스턴스를 찾을 수 없습니다.")
        print("블루스택이 실행 중인지 확인해주세요.")
        sys.exit(1)

    print(f"블루스택 PID: {pid} (Tiramisu64_2)")

    # 설정
    key = 't'  # 전송할 키
    key_code = get_key_code(key)

    if key_code is None:
        print(f"오류: '{key}' 키를 지원하지 않습니다.")
        sys.exit(1)

    print(f"키 '{key}' (코드: {key_code})를 블루스택에 전송합니다.")
    print("종료하려면 Ctrl+C를 누르세요.\n")

    # 주기적 모드로 실행 (1초마다 키 입력)
    print("주기적 모드로 실행합니다 (1초마다 키 입력)...")
    send_key_periodic(pid, key_code, interval=1.0)


if __name__ == "__main__":
    main()
