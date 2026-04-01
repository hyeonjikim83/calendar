# App Architecture and Implementation Plan

## 1. Goal
이 문서는 v1 구현을 위한 기술 구조와 개발 순서를 정리한다.
목표는 핵심 UX를 가장 작은 복잡도로 안정적으로 구현하는 것이다.

## 2. Recommended Stack
- Platform: iPhone-only iOS app
- App UI shell: SwiftUI
- Month calendar surface: UIKit-backed implementation preferred
- Widget: WidgetKit
- Persistence: local-first

## 3. Why This Architecture
- SwiftUI는 앱 구조, 상태 연결, 시트/네비게이션에 적합하다.
- 월간 캘린더는 셀 밀집도, multi-day rendering, drag gesture, hit testing 때문에 UIKit-backed 방식이 더 안정적이다.
- WidgetKit은 iOS 홈 위젯의 표준 경로다.

## 4. Proposed App Modules

### 4.1 App Layer
- App entry
- Scene setup
- dependency composition

### 4.2 Feature Layer
- CalendarMonthFeature
- EventCreateFeature
- EventDetailFeature
- WidgetFeature

### 4.3 Domain Layer
- CalendarEvent model
- DateRange model
- CalendarMonth model or month view state
- Event creation/update/delete use cases

### 4.4 Data Layer
- EventRepository protocol
- LocalEventRepository implementation
- Widget data provider bridge

## 5. Suggested Data Model

### CalendarEvent
- id
- title
- startDate
- endDate
- isAllDay
- notes (optional)
- createdAt
- updatedAt

### Derived UI Concepts
- single-day event
- multi-day event
- event segments per visible week row
- overflow count per date cell

## 6. Main State Responsibilities

### Month Screen State
- current visible month
- selected drag range
- events for visible month range
- loading/reload state if needed

### Create/Edit State
- draft title
- draft start date
- draft end date
- validation state

### Widget State
- today summary
- month snapshot data
- deep link target metadata

## 7. Gesture Strategy

### Single-Day Create
- tap on empty date cell

### Multi-Day Create
- drag gesture over date cells
- derive start and current end date from touch path
- highlight interim range during drag
- commit range on drag end

### Interaction Rules
- existing event tap must not accidentally trigger create drag
- vertical scroll or month paging policy must be explicitly defined
- if drag threshold is not met, treat as tap

## 8. Rendering Strategy for Month View
- render month as 7-column grid across 5~6 rows
- render date labels first
- render event pills/bars in a separate layout layer
- split multi-day events across visible week rows when needed
- cap visible items per day and compute overflow presentation

## 9. Storage Strategy
- v1 uses a local-first repository
- goal is to validate UX before sync complexity
- app and widget should share data through an appropriate shared container when widget integration starts

## 10. Widget Strategy
- start with read-oriented widget
- small widget: today summary
- medium widget: compact month snapshot or today + upcoming
- update widget when local data changes
- deep link into the app with date context

## 11. Non-Goals in Architecture v1
- system calendar sync
- cloud collaboration
- recurrence engine
- push-driven widget updates from remote backend
- multi-platform shared code strategy

## 12. Development Phases

### Phase 1 — Core Calendar Rendering
- month grid
- date states
- visible event rendering

### Phase 2 — Event Creation
- single-day tap create
- multi-day drag create
- quick create sheet

### Phase 3 — Event Editing
- detail/edit screen
- delete flow
- live month refresh after change

### Phase 4 — Persistence
- local repository
- app relaunch persistence

### Phase 5 — Widget
- widget timeline data
- small/medium layouts
- deep link integration

### Phase 6 — Polish
- overflow rules
- animation/feedback
- empty states
- performance tuning

## 13. Key Edge Cases
- drag starting on one week and ending on another
- drag ending outside valid cell area
- multi-day event spanning month boundaries
- too many events in one date cell
- editing an event so it changes from single-day to multi-day or the reverse
- time zone/date-boundary edge cases if timed events are introduced later

## 14. Recommended Immediate Next Step
개발 시작 전 바로 필요한 것은 두 가지다.

1. 화면별 디자인 시안 확보
2. month view interaction 프로토타입 검증

특히 drag-to-create 감각은 문서보다 프로토타입에서 빨리 검증하는 것이 좋다.
