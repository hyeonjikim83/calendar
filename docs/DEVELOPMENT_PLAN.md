# Development Plan (iPhone Calendar App) — v1 Start-to-Release

## 0) 목표
`docs/PRD.md`, `docs/SCREENS.md`, `docs/ARCHITECTURE.md`, `docs/DESIGN_REVIEW.md`, `docs/Design_Spec.md`를 기반으로
개발을 바로 시작할 수 있는 태스크 분해 플랜을 만든다.

**핵심 골든룰**: 위젯은 보기/진입, 본 앱은 편집.

---

## 1) 프로젝트 구조 (Xcode 기준)

```
CalendarKit/
├── App/
│   ├── CalendarApp.swift
│   ├── CalendarAppEntry.swift
│   ├── AppDependencies.swift
│   └── Resources/Assets.xcassets
├── Core/
│   ├── Domain/
│   │   ├── CalendarEvent.swift
│   │   ├── DateRange.swift
│   │   ├── MonthModel.swift
│   │   └── EventStoreProtocol.swift
│   ├── Application/
│   │   ├── CreateEventUseCase.swift
│   │   ├── UpdateEventUseCase.swift
│   │   ├── DeleteEventUseCase.swift
│   │   ├── LoadMonthUseCase.swift
│   │   └── LoadWidgetDataUseCase.swift
│   └── Infrastructure/
│       ├── LocalEventRepository.swift
│       ├── SharedStorage.swift
│       └── WidgetDataBridge.swift
├── Features/
│   ├── CalendarMonth/
│   │   ├── CalendarMonthView.swift (SwiftUI 호스팅)
│   │   ├── CalendarMonthViewModel.swift
│   │   ├── CalendarMonthState.swift
│   │   └── CalendarMonthFeatureTests.swift
│   ├── EventCreate/
│   │   ├── QuickCreateSheet.swift
│   │   ├── QuickCreateViewModel.swift
│   │   ├── EventCreateFeatureTests.swift
│   │   └── EventDetailSheet.swift
│   └── Settings/
│       └── SettingsView.swift
├── UI/
│   ├── MonthGrid/
│   │   ├── CalendarMonthGridController.swift (UIKit)
│   │   ├── CalendarMonthGridView.swift (UIViewRepresentable wrapper)
│   │   ├── CalendarDayCell.swift (UIKit cell)
│   │   └── CalendarMonthLayoutEngine.swift
│   ├── Components/
│   │   ├── EventPillView.swift
│   │   ├── MultiDayBarView.swift
│   │   ├── HeaderView.swift
│   │   └── EmptyStateView.swift
│   └── Theme/
│       ├── CalendarDesignTokens.swift
│       └── ColorPalette.swift
├── Widget/
│   ├── CalendarWidgetExtension/
│   │   ├── CalendarWidget.swift
│   │   ├── CalendarWidgetEntry.swift
│   │   ├── CalendarWidgetTimelineProvider.swift
│   │   └── CalendarWidgetBundle.swift
│   └── AppIntents/
│       ├── OpenCalendarIntent.swift
│       └── OpenEventIntent.swift
└── Tests/
    ├── DomainTests/
    ├── RepositoryTests/
    ├── CalendarGridTests/
    └── GestureTests/
```

---

## 2) 시작 전 필수 결정 (오늘 끝내기)
1. 월간 헤더 우측 액션 1순위를 `Quick Add`로 할지 `Search`로 할지 확정
2. WidgetKit 소형/중형 각각 한 줄 문구 또는 미니 리스트 중 어떤 레이아웃 우선
3. 다수 일정 표시 overflow 형태 `+N` 위치/크기 기준 고정
4. Day detail 진입은 `일자별 상세 시트`로 통일 여부

---

## 3) 단계별 태스크 분해

### Phase 0 — 골격/토대 (0.5일)
- **P0-1** Xcode 프로젝트 생성 (App target + Widget Extension target)
- **P0-2** SwiftUI + MVVM/클린 구조 골격 생성
- **P0-3** Design Tokens/색상/폰트/spacing 기본 상수화
- **P0-4** 라우팅/Deep Link 라우터 초기화 (`today`, `date`, `eventId` 파라미터)

### Phase 1 — 데이터 코어 (1일)
- **P1-1** `CalendarEvent`, `DateRange`, `MonthModel` 도메인 타입 구현
- **P1-2** `EventRepository` 프로토콜 정의
- **P1-3** 로컬 저장소 구현(영속성 초기 버전: UserDefaults/파일/SwiftData 중 1개 선택)
- **P1-4** 월간 조회 use-case 및 이벤트 생성/수정/삭제 use-case 구현
- **P1-5** Widget 데이터 읽기용 브리징 유틸 구현(앱/위젯 공유 방식 준비)
- **P1-6** Repository 및 use-case 단위 테스트 작성

### Phase 2 — 월간 그리드 렌더링 (1일)
- **P2-1** UIKit 월간 그리드 컨트롤러 뼈대 (7열 고정, 5~6주)
- **P2-2** 날짜 셀 상태 렌더링: 현재월/이전월/다음월, today, events-present
- **P2-3** single-day pill, multi-day bar 렌더링 기본 구현
- **P2-4** overflow 표시 (`+N`) 규칙 적용
- **P2-5** SwiftUI wrapper로 호스팅하여 앱 화면에 연결
- **P2-6** 스냅샷 테스트 또는 UI 렌더링 단위 점검

### Phase 3 — 제스처/입력 체계 (1일)
- **P3-1** 탭 제스처: 빈 셀 quick create entry
- **P3-2** 드래그 제스처: 시작-끝 셀 추적, 실시간 범위 하이라이트
- **P3-3** 드래그 종료 시 범위 생성 진입 (단, 의도 없는 드래그는 tap으로 fallback)
- **P3-4** 셀 hit-testing 정리: 이벤트 pill tap 영역 44x44 최소
- **P3-5** 스크롤과 월 이동 충돌 규칙 정의
- **P3-6** 제스처 동작 테스트: 기본 케이스 8개 이상 작성

### Phase 4 — Quick Create / Detail 흐름 (1일)
- **P4-1** QuickCreateSheet 구현 (제목 우선)
- **P4-2** 탭 생성/드래그 생성 공통 진입 로직 통합
- **P4-3** 저장/취소/유효성(제목 필수) 처리
- **P4-4** Event Detail/Edit 화면 구현 및 저장/삭제 연결
- **P4-5** 범위 수정/단일 수정 반영 후 월간 화면 즉시 리렌더

### Phase 5 — 위젯 구현 (1일)
- **P5-1** Widget entry model/TimelineProvider 구현
- **P5-2** 2x2 small 위젯 레이아웃
- **P5-3** 2x4 medium 위젯 레이아웃
- **P5-4** widget deep-link 구현(today/date/event)
- **P5-5** 앱 데이터 변경 시 위젯 reload 연동
- **P5-6** 위젯 렌더링/인터랙션 제한 점검

### Phase 6 — 통합/QA/품질 (1일)
- **P6-1** 전체 플로우 통합: 앱 실행 → 월 표시 → 탭 생성 → 드래그 생성 → 편집 → 위젯 진입
- **P6-2** 다국어 기본 문자열 정리(한국어 기본)
- **P6-3** 다크모드/색 대비/접근성 기본 점검
- **P6-4** 성능 체크: 월 단위 재렌더링, 다수 이벤트 overflow 처리
- **P6-5** 사용자 오동작 시나리오 QA(빠른 반복 탭/돌발 드래그 취소)

---

## 4) 의존성 및 병렬 작업 방식
먼저 **Phase 0/1/2**를 직렬로 시작한 뒤, 2가 끝나면 다음처럼 병렬을 허용한다.

- P2 완료 후: P3와 P4 병렬 가능
- P4의 quick create 저장 로직은 P5에서 위젯에 주입하기 쉬움
- P5는 P1(공유 데이터)이 끝난 뒤 시작
- P6은 Phase 2~5 마무리 후 통합 점검

---

## 5) 오늘의 최소 실행 체크리스트 (MVP 시작 기준)

### A. 완성해야 하는 최소 산출물
- 앱이 실행되고 현재 월이 보인다.
- 빈 날짜 탭으로 이벤트 생성 시트가 열린다.
- 날짜 범위 드래그로 다일정 생성 시트가 열린다.
- 이벤트가 월간 화면에 보인다.
- 편집/삭제가 동작한다.
- small/medium 위젯이 오늘 요약을 보여주고 앱으로 이동한다.

### B. 각 체크 포인트별 Done 기준
- 각 기능 단위마다 스크린샷 + 테스트 1개 이상 또는 명시적 수동 테스트 로그

---

## 6) 리스크 대응 체크
- **월간 월경계 드래그 충돌**: 월간 셀 인덱스 매핑을 정규화 테스트 케이스로 고정
- **드래그 오작동(탭/드래그 판별)**: 이동 임계치 기반으로 임시 상수 분리
- **일정 과밀도**: max visible per cell 규칙 + overflow 정책 고정
- **위젯 제한 오인식**: 기능 설계서 첫 문단에 위젯 역할 1문장 고정

---

## 7) 개발 기간 예측 (1인 기준 기준)
- **초기 MVP (Phase 0~6)**: 약 5~7일 집중 작업
- **버그 수정/안정화**: +2~3일
- **총**: 약 7~10일

---

## 8) 바로 다음 행동
1) `Quick Add` vs `Search` 헤더 액션 우선순위 1개만 지금 정하고
2) Phase 0부터 시작(프로젝트 스캐폴딩 + 데이터 타입 뼈대)
3) Phase 2로 넘어가기 전, 날짜 상태/이벤트 상태 렌더 규칙을 코드 스니펫 단위로 고정
