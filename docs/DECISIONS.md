# Product Decisions

## 1. Core Product Direction
- v1은 개인용 iPhone 캘린더 앱으로 정의한다.
- 앱의 중심은 월간 화면이다.
- 핵심 가치 제안은 빠른 확인과 빠른 입력이다.

## 2. Why Native iOS
- 핵심 난이도는 일반 CRUD가 아니라 월간 캘린더 상호작용이다.
- 특히 날짜 셀 밀집 레이아웃, multi-day bar 렌더링, 드래그 범위 선택, 위젯 연동은 Apple 네이티브 스택이 가장 안정적이다.
- 따라서 cross-platform보다 Native iOS를 우선한다.

## 3. App Architecture Direction
- 앱 전체 구조와 상태 관리는 SwiftUI 중심으로 설계한다.
- 월간 캘린더 메인 화면은 UIKit-backed surface를 고려한다.
- 이유는 복잡한 hit testing, drag gesture, range highlighting, dense month layout 때문이다.
- 위젯은 WidgetKit으로 구현한다.

## 4. Widget Boundary
- 위젯은 glance + deep link 역할로 제한한다.
- 위젯에서 가능한 것:
  - 오늘/다가오는 일정 표시
  - 월간 스냅샷 또는 요약 정보 표시
  - 앱 특정 날짜/화면으로 이동
  - 단순 quick action
- 위젯에서 하지 않는 것:
  - drag로 날짜 범위 선택
  - 텍스트 입력
  - 전체 일정 편집
  - 자유 스크롤형 월간 인터랙션

## 5. Event Creation Rules
- 빈 날짜 탭은 단일 날짜 일정 생성으로 연결한다.
- 날짜 드래그는 여러 날 일정 생성으로 연결한다.
- v1의 다일정 생성은 종일 일정(all-day)을 기본으로 한다.
- 기존 일정 탭은 편집으로 연결한다.

## 6. Scope Boundaries for v1
포함:
- month view
- single-day quick create
- multi-day drag create
- event edit/delete
- widget deep linking
- local persistence

제외:
- shared calendars
- collaboration
- recurrence
- natural language input
- Apple/Google calendar sync
- web/iPad/watch expansion

## 7. Storage Decision
- MVP는 local-first 저장을 기본으로 한다.
- 이유는 sync complexity 없이 핵심 UX를 먼저 검증하기 위해서다.
- Apple Calendar 또는 Google Calendar 연동은 별도 결정으로 분리한다.

## 8. Main Product Risks
- 사용자가 위젯에서 더 많은 편집 기능을 기대할 수 있다.
- 드래그와 스크롤의 충돌 규칙을 초기에 명확히 정의하지 않으면 UX가 쉽게 망가진다.
- 월간 화면은 일정이 많아질수록 정보 밀도가 급격히 올라간다.
- 시스템 캘린더 동기화를 기본 기대치로 보는 사용자와의 기대 불일치가 생길 수 있다.

## 9. Design Collaboration Note
- 디자인 방향은 Gemini를 별도 활용한다.
- 다만 디자인 작업도 아래 결정은 유지해야 한다:
  - month-first 구조
  - widget is glance, app is edit
  - tap for single-day create
  - drag for multi-day create
  - dense but readable month grid
