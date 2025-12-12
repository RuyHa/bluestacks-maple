"""블루스택 관련 유틸리티 함수들"""
import subprocess
import re


def find_bluestacks_pid(instance_name=None):
    """
    블루스택 프로세스의 PID를 찾습니다.

    Args:
        instance_name (str): 인스턴스 이름 (예: 'Tiramisu64_2'), None이면 첫 번째 찾은 것 반환

    Returns:
        int: 블루스택 프로세스 ID, 찾지 못하면 None
    """
    try:
        # ps 명령어로 블루스택 프로세스 찾기
        result = subprocess.run(
            ['ps', 'aux'],
            capture_output=True,
            text=True
        )

        # 블루스택 관련 프로세스 찾기
        bluestacks_patterns = [
            r'BlueStacks',
            r'HD-Player',
            r'HDPlayer',
        ]

        found_pids = []

        for line in result.stdout.split('\n'):
            for pattern in bluestacks_patterns:
                if re.search(pattern, line, re.IGNORECASE):
                    # PID 추출 (두 번째 컬럼)
                    parts = line.split()
                    if len(parts) > 1:
                        try:
                            pid = int(parts[1])
                            # 인스턴스 이름이 지정된 경우 확인
                            if instance_name:
                                if instance_name in line:
                                    return pid
                            else:
                                found_pids.append((pid, line))

                        except ValueError:
                            continue

        # 인스턴스 이름이 지정되지 않았으면 첫 번째 반환
        if found_pids:
            return found_pids[0][0]

        return None
    except Exception as e:
        print(f"프로세스 찾기 오류: {e}")
        return None


def list_bluestacks_instances():
    """
    실행 중인 모든 블루스택 인스턴스를 나열합니다.

    Returns:
        list: [(pid, instance_name), ...] 형태의 리스트
    """
    instances = []
    try:
        result = subprocess.run(
            ['ps', 'aux'],
            capture_output=True,
            text=True
        )

        for line in result.stdout.split('\n'):
            if 'BlueStacks' in line and '--instance' in line:
                parts = line.split()
                if len(parts) > 1:
                    try:
                        pid = int(parts[1])
                        # 인스턴스 이름 추출
                        instance_match = re.search(r'--instance\s+(\S+)', line)
                        if instance_match:
                            instance_name = instance_match.group(1)
                            instances.append((pid, instance_name))
                    except (ValueError, IndexError):
                        continue

        return instances
    except Exception as e:
        print(f"인스턴스 목록 조회 오류: {e}")
        return []


def get_key_code(key):
    """
    문자를 macOS 키 코드로 변환합니다.

    Args:
        key (str): 키 문자 (예: 't', 'v')

    Returns:
        int: 키 코드, 찾지 못하면 None
    """
    # macOS 가상 키 코드 매핑
    key_map = {
        'a': 0, 'b': 11, 'c': 8, 'd': 2, 'e': 14, 'f': 3, 'g': 5,
        'h': 4, 'i': 34, 'j': 38, 'k': 40, 'l': 37, 'm': 46, 'n': 45,
        'o': 31, 'p': 35, 'q': 12, 'r': 15, 's': 1, 't': 17, 'u': 32,
        'v': 9, 'w': 13, 'x': 7, 'y': 16, 'z': 6,
        '0': 29, '1': 18, '2': 19, '3': 20, '4': 21,
        '5': 23, '6': 22, '7': 26, '8': 28, '9': 25,
        'space': 49,
    }

    key_lower = key.lower()
    return key_map.get(key_lower)




