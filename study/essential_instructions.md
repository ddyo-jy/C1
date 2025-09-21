# RISC-V CPU 필수 명령어 가이드

## 개요

이 문서는 RISC-V RV32I 기반 CPU 구현에서 **반드시 구현해야 하는 필수 명령어**들을 설명합니다. 각 명령어가 CPU 구조에서 왜 중요한지, 어떤 하드웨어 컴포넌트와 연관되는지 상세히 분석합니다.

## 명령어 분류 및 CPU 구조 연관성

### 1. R-Type 명령어 (Register-Register Operations) ⭐⭐⭐

**CPU 구조 의존성**: ALU, Register File, Control Unit

#### 1.1 ADD (Addition)
```
Opcode: 0110011, funct3: 000, funct7: 0000000
Format: ADD rd, rs1, rs2
기능: rd = rs1 + rs2
```

**명령어 인코딩 필드 설명**:
- **Opcode (7비트)**: `0110011` = R-Type 명령어 식별자
  - CPU가 "이것은 레지스터-레지스터 연산이다"라고 인식
  - 모든 R-Type 명령어(ADD, SUB, AND, OR 등)는 동일한 opcode 사용
- **funct3 (3비트)**: `000` = ADD/SUB 연산 그룹 식별자
  - R-Type 내에서 연산의 세부 카테고리 구분
  - 같은 funct3을 가진 ADD와 SUB는 funct7으로 최종 구분
- **funct7 (7비트)**: `0000000` = ADD 연산 최종 식별자
  - SUB는 `0100000`으로 구분 (비트 30만 다름)
  - CPU 제어 유닛이 ALU에게 "덧셈을 수행하라"고 지시하는 신호

**32비트 명령어 구조 (R-Type)**:
```
[31:25] [24:20] [19:15] [14:12] [11:7] [6:0]
funct7   rs2     rs1    funct3   rd   opcode
```

**레지스터 필드 설명**:
- **rs1 (5비트)**: 첫 번째 소스 레지스터 (Source Register 1)
  - ADD 연산에서 첫 번째 피연산자가 저장된 레지스터 주소 (x0~x31)
- **rs2 (5비트)**: 두 번째 소스 레지스터 (Source Register 2)
  - ADD 연산에서 두 번째 피연산자가 저장된 레지스터 주소 (x0~x31)
- **rd (5비트)**: 목적지 레지스터 (Destination Register)
  - ADD 연산 결과가 저장될 레지스터 주소 (x0~x31)

**✅ 맞습니다!** 레지스터 파일 구조:
- **5비트 주소** → **32비트 데이터** 접근
- 5비트로 2^5 = 32개 레지스터 주소 지정 가능 (x0~x31)
- 각 레지스터는 32비트 값을 저장

**레지스터 파일 메모리 구조**:
```
주소(5비트)  레지스터명  저장값(32비트)
00000   →   x0    →   0x00000000 (항상 0)
00001   →   x1    →   0x12345678 (예시 값)
00010   →   x2    →   0xABCDEF00 (예시 값)
00011   →   x3    →   0x87654321 (예시 값)
...
11111   →   x31   →   0xFFFFFFFF (예시 값)
```

**ADD x1, x2, x3 실행 과정**:
1. rs1=00010(x2) → 레지스터 파일[2] → 0xABCDEF00 읽기
2. rs2=00011(x3) → 레지스터 파일[3] → 0x87654321 읽기
3. ALU: 0xABCDEF00 + 0x87654321 = 0x33333221
4. rd=00001(x1) → 레지스터 파일[1] ← 0x33333221 쓰기

**ADD 명령어 완전한 인코딩 조건**:
✅ **맞습니다!** ADD 명령어로 인식되려면 다음 3개 필드가 정확해야 합니다:
- `opcode = 0110011` (R-Type 명령어임을 식별)
- `funct3 = 000` (ADD/SUB 그룹임을 식별)
- `funct7 = 0000000` (SUB가 아닌 ADD임을 최종 확정)

**예시**: `ADD x1, x2, x3` 명령어 인코딩
```
[31:25] [24:20] [19:15] [14:12] [11:7] [6:0]
0000000  00011   00010   000   00001  0110011
funct7   rs2(x3) rs1(x2) funct3 rd(x1) opcode
```
→ 이진수: `00000000001100010000000010110011`
→ 16진수: `0x003100B3`

**CPU 디코딩 과정**:
1. `opcode[6:0]` 확인 → `0110011` → "R-Type 명령어구나!"
2. `funct3[14:12]` 확인 → `000` → "ADD 또는 SUB 연산이구나!"
3. `funct7[31:25]` 확인 → `0000000` → "ADD 연산이구나!"
4. 제어 유닛이 ALU에게 "ADD 연산 수행" 신호 전송
5. 레지스터 파일에서 rs1(x2), rs2(x3) 값 읽기
6. ALU에서 덧셈 수행: `x2 + x3`
7. 결과를 rd(x1)에 저장

**왜 필수인가?**
- **기본 산술 연산**: 모든 계산의 기초
- **주소 계산**: 메모리 접근, 배열 인덱싱에 필수
- **ALU 검증**: ALU 하드웨어가 정상 동작하는지 확인하는 가장 기본적인 테스트

**CPU 구조 연관성**:
- **ALU**: 32비트 가산기 회로 필요
- **Register File**: 2-read, 1-write 포트 동시 접근
- **Pipeline**: EX 스테이지에서 실행, 데이터 해저드 발생 가능

#### 1.2 SUB (Subtraction)
```
Opcode: 0110011, funct3: 000, funct7: 0100000
Format: SUB rd, rs1, rs2
기능: rd = rs1 - rs2
```

**왜 필수인가?**
- **비교 연산의 기초**: 분기 조건 판단에 사용
- **음수 처리**: 2의 보수 연산 확인
- **오버플로우 검출**: 산술 오버플로우 처리 메커니즘 검증

#### 1.3 논리 연산 (AND, OR, XOR)
```
AND: funct3: 111, funct7: 0000000
OR:  funct3: 110, funct7: 0000000
XOR: funct3: 100, funct7: 0000000
```

**왜 필수인가?**
- **비트 마스킹**: 특정 비트 조작에 필수
- **플래그 처리**: 상태 레지스터, 제어 신호 처리
- **암호화/해시**: 기본적인 보안 연산의 기초

#### 1.4 시프트 연산 (SLL, SRL, SRA)
```
SLL: Shift Left Logical   (funct3: 001)
SRL: Shift Right Logical  (funct3: 101, funct7: 0000000)
SRA: Shift Right Arithmetic (funct3: 101, funct7: 0100000)
```

**왜 필수인가?**
- **곱셈/나눗셈 대체**: 2의 거듭제곱 연산을 빠르게 처리
- **비트 필드 조작**: 데이터 압축, 네트워크 패킷 처리
- **산술 시프트**: 부호 비트 보존이 중요한 연산

### 2. I-Type 명령어 (Immediate Operations) ⭐⭐⭐

**CPU 구조 의존성**: Immediate Generator, ALU, Register File

#### 2.1 ADDI (Add Immediate)
```
Opcode: 0010011, funct3: 000
Format: ADDI rd, rs1, imm
기능: rd = rs1 + sign_extend(imm)
```

**왜 필수인가?**
- **상수 로딩**: 레지스터에 상수값 저장 (li 의사명령어의 기초)
- **스택 포인터 조정**: 함수 호출/복귀 시 스택 관리
- **루프 카운터**: for/while 루프의 증감 연산

**CPU 구조 연관성**:
- **Immediate Generator**: 12비트 즉시값을 32비트로 부호 확장
- **ID 스테이지**: 명령어 디코딩과 즉시값 생성 동시 수행

#### 2.2 로드 명령어 (LW, LH, LB, LHU, LBU)
```
LW:  Load Word      (funct3: 010) - 32비트 로드
LH:  Load Half      (funct3: 001) - 16비트 로드 (부호 확장)
LB:  Load Byte      (funct3: 000) - 8비트 로드 (부호 확장)
LHU: Load Half Unsigned (funct3: 101) - 16비트 로드 (0 확장)
LBU: Load Byte Unsigned (funct3: 100) - 8비트 로드 (0 확장)
```

**왜 필수인가?**
- **메모리 시스템 검증**: 데이터 메모리 인터페이스 동작 확인
- **데이터 타입 지원**: char, short, int 등 다양한 데이터 타입 처리
- **정렬/비정렬 접근**: 메모리 정렬 처리 메커니즘 검증

**CPU 구조 연관성**:
- **Memory Controller**: 바이트/하프워드/워드 단위 접근 지원
- **Load/Store Unit**: 메모리 접근 주소 계산
- **Data Extension Logic**: 부호/제로 확장 하드웨어

### 3. S-Type 명령어 (Store Operations) ⭐⭐⭐

#### 3.1 스토어 명령어 (SW, SH, SB)
```
SW: Store Word (funct3: 010) - 32비트 저장
SH: Store Half (funct3: 001) - 16비트 저장
SB: Store Byte (funct3: 000) - 8비트 저장
```

**왜 필수인가?**
- **메모리 쓰기 검증**: 데이터 메모리 쓰기 동작 확인
- **변수 저장**: 프로그램 실행 결과를 메모리에 저장
- **I/O 접근**: 메모리 맵 I/O를 통한 외부 장치 제어

### 4. B-Type 명령어 (Branch Operations) ⭐⭐⭐

**CPU 구조 의존성**: Branch Unit, PC Generator, Pipeline Control

#### 4.1 조건부 분기 (BEQ, BNE, BLT, BGE, BLTU, BGEU)
```
BEQ:  Branch if Equal          (funct3: 000)
BNE:  Branch if Not Equal      (funct3: 001)
BLT:  Branch if Less Than      (funct3: 100)
BGE:  Branch if Greater Equal  (funct3: 101)
BLTU: Branch Less Than Unsigned (funct3: 110)
BGEU: Branch Greater Equal Unsigned (funct3: 111)
```

**왜 필수인가?**
- **제어 흐름**: if/else, while, for 문 구현의 핵심
- **파이프라인 해저드**: 분기 예측 실패 시 파이프라인 플러시 검증
- **조건 판단**: 부호/무부호 비교 구분이 중요

**CPU 구조 연관성**:
- **Branch Unit**: 분기 조건 평가 전용 하드웨어
- **PC Mux**: 분기 시 PC 업데이트 경로
- **Pipeline Control**: 분기 실패 시 플러시 신호 생성

### 5. U-Type & J-Type 명령어 ⭐⭐

#### 5.1 LUI (Load Upper Immediate)
```
Opcode: 0110111
Format: LUI rd, imm
기능: rd = imm << 12
```

**왜 필수인가?**
- **32비트 상수 로딩**: ADDI와 함께 임의의 32비트 값 생성
- **주소 계산**: 고정 주소 영역 접근에 필수

#### 5.2 JAL (Jump and Link)
```
Opcode: 1101111
Format: JAL rd, offset
기능: rd = PC + 4; PC = PC + sign_extend(offset)
```

**왜 필수인가?**
- **함수 호출**: 서브루틴 호출의 기본 메커니즘
- **복귀 주소 저장**: 링크 레지스터(ra) 관리
- **무조건 점프**: 긴 거리 점프에 필수

### 6. 시스템 명령어 ⭐

#### 6.1 ECALL
```
Opcode: 1110011, funct3: 000, imm: 000000000000
기능: 시스템 콜 호출
```

**왜 필수인가?**
- **시스템 인터페이스**: OS 서비스 호출
- **예외 처리**: 예외 처리 메커니즘 검증
- **특권 모드 전환**: 사용자/커널 모드 전환 테스트

## CPU 구현 우선순위

### Phase 1: 기본 연산 (최우선) ⭐⭐⭐
1. **ADDI**: 상수 로딩, 기본 테스트
2. **ADD/SUB**: ALU 기본 기능 검증
3. **LW/SW**: 메모리 시스템 검증

### Phase 2: 제어 흐름 ⭐⭐⭐
4. **BEQ/BNE**: 기본 분기 처리
5. **JAL**: 함수 호출 메커니즘

### Phase 3: 완전성 확보 ⭐⭐
6. **논리 연산**: AND, OR, XOR
7. **시프트 연산**: SLL, SRL, SRA
8. **나머지 분기**: BLT, BGE, BLTU, BGEU
9. **데이터 타입**: LH, LB, LHU, LBU, SH, SB

### Phase 4: 고급 기능 ⭐
10. **LUI**: 큰 상수 처리
11. **JALR**: 간접 점프
12. **시스템**: ECALL

## 하드웨어 구현 고려사항

### 1. 파이프라인 해저드
- **데이터 해저드**: Load-Use, RAW 해저드
- **제어 해저드**: 분기 예측 실패
- **구조적 해저드**: 메모리 동시 접근

### 2. 포워딩 (Forwarding)
- **EX-EX 포워딩**: ALU 결과 즉시 사용
- **MEM-EX 포워딩**: 메모리 로드 데이터 포워딩
- **WB-EX 포워딩**: 레지스터 쓰기 데이터 포워딩

### 3. 스톨링 (Stalling)
- **Load-Use 스톨**: 1사이클 지연 필요
- **분기 스톨**: 분기 조건 계산 대기

## 결론

RV32I의 47개 명령어 중에서 위에 나열한 약 20개의 명령어는 **기능적으로 완전한 CPU**를 구현하기 위한 최소 필수 집합입니다. 이들 명령어를 통해:

1. **기본 연산**: 산술/논리 연산 지원
2. **메모리 접근**: 로드/스토어 동작 검증
3. **제어 흐름**: 분기/점프를 통한 프로그램 제어
4. **시스템 인터페이스**: 기본적인 시스템 호출 지원

이 명령어들이 정상 동작하면, 나머지 명령어들은 기존 하드웨어를 확장하는 형태로 비교적 쉽게 추가할 수 있습니다.