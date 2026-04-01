# Design Review — Design_Spec.md

## 1. Summary
`docs/Design_Spec.md`는 전체적인 톤과 감성 방향을 잘 잡았다.
특히 미니멀한 iOS 기반 위에 레트로 픽셀 요소를 accent로만 얹는 방향은 제품 요구와 잘 맞는다.

다만 이 문서를 그대로 확정안으로 쓰기보다, 아래처럼 `채택`, `보류`, `수정 필요`로 나눠서 개발 기준을 고정하는 것이 좋다.

---

## 2. Adopt / 채택할 내용

### 2.1 Visual Direction
- 전체 톤은 `Retro-Soft: Calm, clear, and gently nostalgic` 방향으로 채택
- 본체는 iOS-native, 레트로 픽셀 요소는 accent만 사용
- 화이트 기반 레이아웃 + 소프트 그레이 이벤트 pill + 파스텔 포인트 컬러 채택

### 2.2 Calendar Readability Principles
- 월간 그리드는 고정적인 7열, 5~6주 레이아웃 유지
- 일정이 많아도 읽히도록 플랫하고 과하지 않은 시각 처리 유지
- grid 내부는 강한 그림자보다 평면적인 표현을 사용

### 2.3 Interaction Direction
- 탭 = 단일 날짜 quick create
- 드래그 = 다중 날짜 범위 선택 후 create
- 드래그 중 범위 하이라이트 필요
- 기존 이벤트는 충분한 hit target 보장 필요
- haptic feedback 사용 방향 채택

### 2.4 Widget Direction
- 위젯은 glanceable information + deep link 역할로 제한
- 소형 위젯은 오늘 중심
- 중형 위젯은 월 요약 또는 upcoming summary 중심
- 위젯 내 복잡한 편집 상호작용은 제외

---

## 3. Modify Before Adoption / 수정 후 채택할 내용

### 3.1 Header Actions
현재 제안:
- Today
- Settings

권장 수정:
- Today
- Search 또는 Quick Add

이유:
- 설정은 메인 헤더의 1차 액션 우선순위가 아니다
- 제품 핵심은 빠른 탐색과 빠른 입력이므로 Search/Quick Add가 더 자연스럽다

### 3.2 Pixel Font Usage
현재 제안:
- Month/Year header에 pixel accent font 사용

권장 수정:
- 헤더 전체에 픽셀 폰트를 직접 쓰기보다,
  - 아이콘
  - 배지
  - empty state
  - 작은 보조 라벨
  중심으로 제한

이유:
- 헤더는 반복적으로 많이 보는 정보라 가독성이 더 중요하다
- 감성은 accent로도 충분히 유지 가능하다

### 3.3 Quick Create Sheet Scope
현재 제안:
- 큰 제목 필드
- 색상 선택 row

권장 수정:
- v1 기본 quick create는 `제목 중심`으로 유지
- 색상 선택은 보조 옵션 또는 확장 모드로 이동

이유:
- 빠른 생성 플로우는 입력 마찰이 적을수록 좋다
- 초기 MVP에서 옵션이 많아지면 핵심 가치가 약해진다

### 3.4 Single-Day Event Visuals
현재 제안:
- no background color initially (or soft gray)

권장 수정:
- 명확한 soft gray pill 기본형으로 고정

이유:
- 월간 화면에서는 이벤트의 존재 여부를 빠르게 읽는 것이 중요하다
- 배경 없는 텍스트형은 밀도가 올라갈수록 읽기 어려워진다

### 3.5 Tap vs Drag Rule Wording
현재 제안:
- Tap = <0.25s, no XY movement

권장 수정:
- `짧은 터치 + 유의미한 이동 없음 = tap`
- `이동 임계치 초과 = drag`

이유:
- 고정 시간값은 기기/체감/구현에 따라 쉽게 부자연스러워질 수 있다
- 문서에는 UX 원칙만 남기고 세부 threshold는 구현/프로토타입에서 튜닝하는 것이 좋다

---

## 4. Defer / 보류할 내용

아래는 좋지만 v1 범위를 키우므로 보류한다.

- digital stickers for quick input
- pinch-to-zoom density control
- theme unlock / multiple palettes

위 항목들은 `v2+ exploration`으로 분리한다.

---

## 5. Practical UI Decisions to Lock Now

### Main Calendar Header
- Month/Year text는 SF Pro 계열 유지
- 좌우 월 이동 버튼 유지
- Today 액션 유지
- Search 또는 Quick Add 중 하나를 우선 배치

### Date Cell States
- normal
- today
- out-of-month
- selected
- drag-range
- has-events

### Event Styles
- single-day event = soft gray pill
- multi-day event = pastel bar
- overflow = `+N` 형태 우선 검토

### Quick Create
- 첫 입력은 제목
- 날짜 정보는 prefilled
- 저장/취소 명확
- 추가 옵션은 확장 영역으로 분리 가능

### Widget
- small: today 중심
- medium: compact month or upcoming summary
- interaction은 app entry 중심

---

## 6. Recommended Next Prompt for Gemini

아래 프롬프트로 한 번 더 다듬으면, 현재 디자인 방향을 제품 제약에 더 잘 맞출 수 있다.

```text
Refine the previous calendar app design spec into a more implementation-ready version.

Keep these decisions fixed:
- Use iOS-native readability first, retro pixel elements only as accents
- Do not use a pixel font for the primary month/year header unless readability remains excellent
- The main header should prioritize Today and Search or Quick Add over Settings
- Single-day events should use a clear soft-gray pill style by default
- Quick create should be title-first and minimal; color selection should be secondary or optional
- Tap vs drag should be described by movement threshold and interaction intent, not rigid timing rules
- Widget remains glanceable + deep-link only
- Optional ideas like stickers, pinch-to-zoom, and theme unlock should be treated as v2+ only

Now rewrite the design system and screen specs with these constraints.
Be explicit about:
- header layout options
- date cell state visuals
- event pill and multi-day bar rules
- overflow handling
- quick create information hierarchy
- realistic widget layout choices
- how retro accents appear without hurting readability
```

---

## 7. Final Recommendation
현재 `Design_Spec.md`는 방향성 문서로는 충분히 좋다.
다만 실제 구현 기준으로는 이 리뷰 문서를 함께 보고 의사결정을 고정해야 한다.

권장 운영 방식:
1. `Design_Spec.md` = 디자인 초안
2. `DESIGN_REVIEW.md` = 채택/보류/수정 결정
3. 수정 프롬프트로 Gemini 재요청
4. 그 결과를 바탕으로 최종 handoff spec 확정
