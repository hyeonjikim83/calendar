# Screen Specifications

## 1. Overview
이 문서는 v1 기준 화면별 목적, 주요 UI, 핵심 상태, 주요 액션을 정리한다.
디자인과 개발 모두 이 문서를 기준으로 화면 책임을 나눈다.

---

## 2. Main Monthly Calendar Screen

### Purpose
- 앱의 핵심 홈 화면
- 한 달 전체의 일정 밀도를 빠르게 확인
- 단일 일정 생성과 여러 날 일정 생성을 시작하는 진입점

### Primary UI Regions
1. Header
   - 현재 월/연도 표시
   - 이전 월/다음 월 이동 버튼
   - 오늘으로 이동 액션
   - 검색 또는 보조 액션 아이콘 자리

2. Weekday Row
   - 일~토 7열 표시
   - 주 시작 요일은 v1에서 고정 또는 설정 가능 여부를 후순위로 둔다

3. Month Grid
   - 7열 x 5~6주 구조
   - 이전/다음 달 날짜 포함 가능
   - 날짜 숫자 표시
   - 오늘 상태 표시
   - 선택 중 상태 표시
   - 일정 존재 상태 표시

4. Event Layer
   - 단일 날짜 일정 pill
   - 여러 날 일정 bar
   - overflow 또는 더보기 처리

5. Bottom Navigation or Bottom Area
   - v1에서는 고정 탭바 또는 최소 하단 액션 영역
   - 캘린더 중심 앱이므로 하단 구조는 단순하게 유지

### Key States
- 기본 상태
- 오늘 포함 상태
- 선택 중 범위 상태
- 일정이 없는 상태
- 일정이 많은 상태
- 다른 달 날짜가 보이는 상태

### Core Interactions
- 빈 날짜 탭 → 단일 날짜 quick create
- 날짜 드래그 시작 → 날짜 범위 선택 시작
- 날짜 드래그 종료 → multi-day quick create
- 기존 일정 탭 → 일정 상세/편집 진입
- 월 이동 버튼 탭 → 이전/다음 월 이동
- 오늘 버튼 탭 → 현재 월 및 오늘로 이동

### Behavioral Rules
- 탭과 드래그의 구분 기준이 명확해야 한다
- 드래그 중에는 선택 범위가 즉시 시각적으로 반영되어야 한다
- 월 경계를 넘어가는 범위도 선택 가능해야 한다
- 일정이 너무 많을 경우 전체 표시 대신 제한된 개수 + overflow 힌트를 준다

### Open Design Questions for Gemini
- 일정 overflow를 숫자 배지로 할지, 더보기 텍스트로 할지
- multi-day bar의 시작/중간/끝 시각 언어를 얼마나 강하게 줄지
- 픽셀 감성을 어느 정도까지 UI 본체에 섞을지

---

## 3. Quick Create Sheet

### Purpose
- 가능한 적은 단계로 새 일정을 만든다
- 탭 생성과 드래그 생성을 하나의 공통 진입 시트로 처리한다

### Entry Conditions
- 빈 날짜 탭
- 날짜 범위 드래그 종료

### Required Fields
- 제목
- 시작일
- 종료일
- 종일 여부(v1에서는 기본 on 또는 숨김 처리 가능)

### Default Behavior
- 단일 날짜 탭 진입 시 시작일 = 종료일
- 드래그 진입 시 시작일/종료일 자동 입력
- 첫 포커스는 제목 필드

### Actions
- 저장
- 취소
- 자세히 보기 또는 확장 편집 진입

### UX Rules
- 저장 전 필수 입력은 제목만 요구하는 방향이 가장 간단하다
- 사용자가 아무 입력 없이 닫으면 생성되지 않는다
- 드래그로 만든 일정은 기본적으로 종일 일정으로 생성한다

---

## 4. Event Detail / Edit Screen

### Purpose
- 기존 일정의 내용을 확인하고 수정/삭제한다

### Main Content
- 제목
- 시작일
- 종료일
- 종일 여부
- 메모(optional, v1에서 포함 여부는 구현 시점 결정)
- 삭제 버튼

### Actions
- 저장
- 삭제
- 뒤로 가기 또는 닫기

### Behavioral Rules
- 수정 저장 시 월간 화면에 즉시 반영
- 삭제 시 확인 단계 여부는 디자인/제품 판단에 따름
- multi-day 일정 수정 시 기간이 bar 렌더링에 반영되어야 함

---

## 5. Search Screen (Optional for v1.1)

### Purpose
- 일정명을 빠르게 찾는다

### Note
- PRD상 MVP 핵심은 아니므로, 구현 우선순위는 낮다
- 화면 자리만 미리 고려하고 v1 본개발에서는 제외 가능

---

## 6. Widget Specifications

### Purpose
- 앱을 열지 않고 오늘/다가오는 일정 또는 월 요약을 빠르게 확인한다
- 앱의 적절한 화면으로 진입시킨다

### Small Widget
- 오늘 날짜 강조
- 오늘 일정 1~2개 또는 일정 수 표시
- 탭 시 앱의 오늘 화면/현재 월로 이동

### Medium Widget
- 월간 스냅샷 또는 오늘+다가오는 일정 조합
- 일정 존재를 점, 개수, 간단한 bar로 표현 가능
- 탭 시 특정 날짜 또는 메인 캘린더로 이동

### Widget Rules
- 위젯은 편집 UI가 아니다
- 드래그 선택 없음
- 텍스트 입력 없음
- 복잡한 셀별 상호작용을 전제로 설계하지 않음

---

## 7. Cross-Screen Interaction Rules

### Date Selection
- 탭은 단일 날짜 생성
- 드래그는 다중 날짜 생성

### Existing Event Interaction
- 기존 일정 탭은 수정
- 새 일정 생성 제스처와 기존 일정 탭이 충돌하지 않아야 함

### Navigation
- 위젯 → 앱 진입 시 관련 날짜 컨텍스트 유지
- 생성/수정 완료 후에는 항상 메인 월간 화면으로 자연스럽게 복귀

### Feedback
- 저장 성공 시 즉시 월간 화면에 반영
- 드래그 선택 중 시각적 피드백 필수
- 삭제 시 결과가 즉시 반영되어야 함
