# Digi Pet Widget Layout Update

## Changes Made
Updated the Digi Pet widget to match the exact Figma design layout for the LCD screen display.

## New Layout Structure

### LCD Screen Display Elements (from Figma node-id=51-911)

**In Progress State:**
```
┌─────────────────────────┐
│ $                   🐾  │  <- Currency (top left) + Pet hand (top right)
│                         │
│          56             │  <- Amount (center)
│                         │
│                    .75  │  <- Cents (bottom right)
└─────────────────────────┘
```

**Element Positioning:**

1. **Currency Symbol** (`$`)
   - Position: Top left corner
   - Font: Ark Pixel 10px M zh_cn, size 16px
   - Color: Black 60% opacity
   - Padding: 8% from left, 10% from top

2. **Pet Hand Image** (🐾)
   - Position: Top right corner
   - Size: 15% × 13% of LCD screen
   - Padding: 8% from right, 8% from top
   - Asset: `widget-face-digipet-pet`

3. **Amount** (`56`)
   - Position: Center
   - Font: Ark Pixel 10px M zh_cn, size 34px
   - Color: Black 60% opacity
   - Shows integer part only

4. **Cents** (`.75`)
   - Position: Bottom right corner
   - Font: Ark Pixel 10px M zh_cn, size 20px
   - Color: Black 60% opacity
   - Padding: 10% from right, 12% from bottom
   - Format: `.XX` (includes decimal point)

### State Variations

**Congratulations State:**
- Same layout as in progress
- Heart icon replaces pet hand (top right)
- Asset: `widgt-face-digipet-pet-heart`
- Heart size: 12% × 12% of LCD screen

**Off Day State:**
- Only shows "..." in center
- Font: 34px, black 60% opacity
- No other elements displayed

## Implementation Details

### Key Changes from Previous Version

**Before:**
- Used `AnimatedCentsView` component (single HStack)
- All text combined in one line
- White text on dark background
- Simple centered layout

**After:**
- Uses `GeometryReader` + `ZStack` for precise positioning
- Individual elements with frame alignment
- Black text (60% opacity) on light LCD screen
- Corner-positioned elements matching Figma

### Code Structure

```swift
GeometryReader { lcdGeometry in
    ZStack {
        // Top left: Currency
        Text("$")
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(...)

        // Top right: Pet hand or Heart
        Image("widget-face-digipet-pet")
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .padding(...)

        // Center: Amount
        Text("56")
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

        // Bottom right: Cents
        Text(".75")
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            .padding(...)
    }
}
```

### Responsive Sizing

All elements use relative sizing based on `lcdGeometry`:
- Pet hand: 15% × 13% of LCD width
- Heart: 12% × 12% of LCD width
- Padding: Percentages (8%, 10%, 12%) for consistent spacing
- Maintains proportions across all device sizes

## Visual Design

**LCD Screen:**
- Background: `#CFCFCF` (light gray)
- Inner shadow: black 25% opacity, offset (4, 4)
- Corner radius: 4pt
- Size: 50% of widget width/height
- Rounded rectangle shape

**Text Style:**
- All text: Black at 60% opacity
- Matches Figma design exactly
- Pixel font creates retro aesthetic

## Files Modified

```
SalaryCounterWidget/SalaryCounterWidgetView.swift:
  - digiPetInProgressView() - Complete rewrite with ZStack layout
  - digiPetCongratulationsView() - Updated with heart icon positioning
  - digiPetOffDayView() - Simplified center-aligned text
```

## Testing

1. **Build and run** on simulator/device
2. **Check layout** during work hours:
   - [ ] Currency in top left
   - [ ] Pet hand in top right
   - [ ] Amount centered
   - [ ] Cents in bottom right
3. **Check congratulations** after work:
   - [ ] Heart icon in top right
   - [ ] Total amount displayed correctly
4. **Check off day**:
   - [ ] Only "..." displayed in center
5. **Test all 4 themes** (blue, yellow, pink, green)
6. **Test different device sizes** for responsive layout

## Design Reference

- **Figma URL**: https://www.figma.com/design/28is5e1Mxn6inooWVzFA3b/Motivcount?node-id=51-911
- **Node ID**: 51-911
- **Layout matches**: Screenshot shows exact positioning

---

**Updated:** 2026-01-31
**Figma Node:** 51-911
**Status:** Layout updated to match Figma design
