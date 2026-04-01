# Month-First Calendar App: Implementation-Ready Design Spec (v1)

## 1. Visual Strategy & Retro Accents
**"iOS-Native Readability First, Retro-Soft Accents Second"**
The app must feel like a modern, high-performance iOS calendar while retaining a distinct, warm personality. 
- **Readability**: All data-heavy areas (calendar grid, event titles, month/year header) use **SF Pro Rounded** to guarantee perfect legibility at a glance.
- **Where Retro Lives**: Pixel-art and retro styling are strictly reserved for non-text accents:
  - Header action icons (e.g., a pixel-art "Sun" for Today, a pixelated "+" for Quick Add).
  - Empty state illustrations (e.g., a small pixel coffee cup on an empty day detail view).
  - The "Today" highlight inside the calendar grid (e.g., a subtle pixel-art sparkle or underline).

## 2. Design System

### Colors
- **Backgrounds**: Pure White (`#FFFFFF`) / True Black (`#000000`) for dark mode.
- **Text**: Off-black (`#1C1C1E`), Secondary info in subtle Gray (`#8E8E93`).
- **Event Elements**: 
  - **Single-Day Default**: Clear, soft-gray pill (`#F2F2F7`).
  - **Multi-Day Themes**: Soft, pastel tones limited to Mint (`#E0F4EA`), Peach (`#FFDAB9`), Lavender (`#E6E6FA`), and Baby Blue (`#D4E4FF`). 

### Typography
- **Primary**: SF Pro Rounded (Friendly, legible, native).
- *Strict Rule*: Do not use pixel fonts for the primary month/year header, dates, or event titles.

---

## 3. Screen Specifications

### Main Calendar Screen
- **Header Layout**:
  - `Left`: Month & Year (SF Pro Rounded, Semi-Bold, large, highly readable).
  - `Right (Actions)`: Prioritize `[Today]` and `[Quick Add +]` or `[Search]`. Settings shifted to a secondary menu or profile tap. 
- **Date Cell State Visuals**:
  - *Normal*: Standard dark gray text.
  - *Out of Month*: Faded gray (`#D1D1D6`).
  - *Today*: Date number inverted against a vibrant pastel circle (or soft black). A tiny pixel-art spark/dot sits just below the number.
  - *Dragging / Selected Range*: A continuous soft pastel background highlights the grid cells under the finger.
- **Event Pill & Multi-Day Bar Rules**:
  - *Single-Day*: Small soft-gray pill (`#F2F2F7`), left-aligned text, no leading icon, truncated text (`...`). Corners are `4pt` rounded rectangles.
  - *Multi-Day*: A continuous pastel-colored background spanning multiple cells. Bar edges are fully rounded (`8pt` pill shape). Text only displays on the far left block and is visually continuous through grid borders.
- **Overflow Handling**:
  - Standard iPhone size shows max 3 events per row. 
  - If a 4th event exists, display a highly legible `+2` at the bottom-right of the date cell.
  - Tapping an overflowed date cell immediately expands that day in the Event Detail sheet.

---

## 4. Quick Create Sheet Spec

*Information Hierarchy: Title first, minimal friction.*

- **Trigger**: Releasing a tap or finishing a drag over an empty calendar slot.
- **Animation**: Native bottom-sheet presentation.
- **Input Flow / Hierarchy**:
  1. **Primary**: Huge, borderless **Title Input Field**. Keyboard activates instantly upon the sheet opening. 
  2. **Context**: Subtle label confirming the date (e.g., "Apr 5" or "Apr 5 - Apr 8") displayed just above the title.
  3. **Secondary (Optional)**: A discreet row of small pastel color pickers for categorization. Default is the soft-gray pill.
  4. **Action**: Native "Save" / "Done" button integrated into the keyboard or top-right of the sheet.

---

## 5. Interaction Model: Tap vs. Drag

*Interaction intent is decoupled from rigid timing (like a strict 0.2s timer) and instead relies on user movement.*

- **Tap Intent (Quick Create Single Day)**: 
  - User places finger and lifts it within a standard tap threshold without moving horizontally/vertically. 
  - Immediately opens the Quick Create Sheet pre-filled for that single date.
- **Drag Intent (Quick Create Multi-Day)**: 
  - User touches a date and **moves their finger** across the grid. The app continuously updates the visually highlighted range based on the finger's position.
  - Lifting the finger finalizes the range selection and immediately opens the Quick Create Sheet with the selected date span.
- **Edit Intent (Modify Existing)**: 
  - Tapping explicitly on an existing event pill (which commands a generous touch target of `44x44pt`) opens the full Event Detail/Edit screen.

---

## 6. Widget Specs

*Widgets are strictly glanceable and serve as deep-links. No direct editing or text input.*

- **Small Widget (2x2)**: 
  - Huge "Today" date number (using SF Pro Rounded).
  - A dynamic, data-driven visual (e.g., 2 soft-gray pills showing the next immediate events). 
  - Tap Behavior: Deep-links directly to the "Today" context in the main app.
- **Medium Widget (2x4)**: 
  - Splits the canvas. 
  - Left side: Today's date with a subtle pixel-art accent (like a small weather or mood icon). 
  - Right side: A mini multi-day timeline showing colored bars for events later in the week, or a cleanly stacked list of upcoming events.
  - Tap Behavior: Tapping a specific event deep-links to that event's detail screen.

---

## 7. Future Considerations (v2+)
*The following are explicitly deferred from MVP to maintain strict focus on core reliable mechanics:*
- Drag-and-drop pixel-art stickers as quick-events.
- Semantic pinch-to-zoom for dynamically viewing more/fewer vertical events per day.
- Custom aesthetic unlockable themes (e.g., "Strawberry Milk", "Matcha" pastel sets).
