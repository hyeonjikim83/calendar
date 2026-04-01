# Design Prompts for Gemini

## Usage Note
- 아래 프롬프트는 제품 구조가 이미 확정된 상태에서 비주얼 시스템과 화면 디테일을 뽑기 위한 것이다.
- 기능 범위를 바꾸는 용도가 아니라, 정해진 구조를 더 완성도 있게 시각화하는 용도로 사용한다.

## Prompt 1 — Visual Direction
```text
iPhone calendar app UI design for a monthly view. Minimal white layout, soft gray event pills, retro pixel-art accent icons, playful but clean Korean productivity app aesthetic. Need clear tap targets, dense but readable monthly grid, multi-day event bars, and iOS-native feeling. Provide visual system, spacing, typography, color palette, component rules, and screen mockup directions for main calendar, event create sheet, and widget.
```

## Prompt 2 — Production Component Spec
```text
Design a production-ready component spec for an iPhone monthly calendar app. Include monthly grid cell states, today/selected/range states, event pill variants, multi-day bar behavior, header, bottom tab, quick add sheet, and widget layouts. Prioritize touch ergonomics and iOS consistency.
```

## Prompt 3 — Style Translation from Reference
```text
Use the attached reference images as style inspiration only. Keep the app original, but match the emotional tone: minimal, cute, retro pixel accent, spacious white background, subtle pastel highlights, calm gray schedule pills. Translate this into a cohesive iPhone app design system.
```

## Prompt 4 — Main Calendar Screen Detail
```text
Design the main monthly calendar screen for an iPhone personal calendar app. The screen should prioritize fast month scanning and fast event creation. Include a month header, lightweight action icons, a 7-column month grid, support for stacked day events, support for multi-day bars, and clear visual treatment for today, selected dates, and drag-selected ranges. Keep it minimal, calm, and iOS-native with slight retro pixel-art accents.
```

## Prompt 5 — Quick Create Flow
```text
Design a quick-create flow for an iPhone calendar app where tapping a date creates a single-day event and dragging across dates creates a multi-day event. Show the entry sheet, default field hierarchy, compact title-first interaction, and expanded edit mode. Optimize for low friction and clear confirmation.
```

## Prompt 6 — Widget Direction
```text
Design small and medium iPhone home screen widgets for a personal monthly calendar app. The widget should feel glanceable and elegant, not overloaded. It may show today, upcoming events, or a compact month snapshot, but should not assume complex editing interactions inside the widget. Emphasize deep-link entry into the app.
```

## Prompt 7 — Guardrails
```text
Important product constraints: the home screen widget is for glanceable information and app entry, not drag selection or full event editing. The main app owns all meaningful create/edit flows. Keep the UI practical for a real iPhone app, not a concept-only design.
```
