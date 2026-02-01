# Digi Pet LCD Screen Diagonal Mask

## Overview
Added a diagonal mask overlay to the LCD screen that covers half of the display area, creating a subtle shading effect for visual depth.

## Implementation

### Diagonal Mask Details

**Position:** Overlays the LCD screen
**Type:** Linear gradient with hard stop
**Direction:** Top-leading to bottom-trailing (diagonal)
**Coverage:** Approximately 50% of screen

### Code Implementation

```swift
RoundedRectangle(cornerRadius: 4)
    .frame(width: geometry.size.width * 0.5, height: geometry.size.height * 0.5)
    .foregroundStyle(Color(hex: 0xCFCFCF)
        .shadow(.inner(color: .black.opacity(0.25), radius: 0, x: 4, y: 4)))
    .overlay(
        // Diagonal mask covering half the screen
        RoundedRectangle(cornerRadius: 4)
            .fill(
                LinearGradient(
                    stops: [
                        .init(color: Color.black.opacity(0.15), location: 0.0),
                        .init(color: Color.black.opacity(0.15), location: 0.48),
                        .init(color: Color.clear, location: 0.52),
                        .init(color: Color.clear, location: 1.0)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
    )
```

### Gradient Stops Breakdown

| Location | Color | Effect |
|----------|-------|--------|
| 0.0 - 0.48 | `black.opacity(0.15)` | Masked area (darker half) |
| 0.48 - 0.52 | Transition zone | Hard edge transition |
| 0.52 - 1.0 | `clear` | Unmasked area (normal brightness) |

### Visual Effect

```
┌─────────────────────┐
│████████░░░░░░░░░░░░░│  ← Top-left darker (masked)
│██████░░░░░░░░░░░░░░░│
│████░░░░░░░░░░░░░░░░░│
│██░░░░░░░░░░░░░░░░░░░│  ← Diagonal split
│░░░░░░░░░░░░░░░░░░░░░│  ← Bottom-right normal
└─────────────────────┘
```

**Diagonal Line:** Runs from top-left to bottom-right
**Masked Half:** Top-left triangle (15% darker)
**Clear Half:** Bottom-right triangle (normal brightness)

## Purpose

1. **Visual Depth:** Creates dimension on the flat LCD screen
2. **Retro Aesthetic:** Mimics vintage LCD displays with viewing angles
3. **Subtle Detail:** 15% opacity keeps it subtle and not overwhelming
4. **Maintains Readability:** Text remains clearly visible on both halves

## LCD Screen Layers (Bottom to Top)

```
1. Base: Light gray background (#CFCFCF)
2. Inner shadow: Bottom-right shadow (depth)
3. Diagonal mask: Top-left darkening (NEW!)
4. Content: Currency, pet, amount, cents (on top)
```

## Mask Properties

- **Opacity:** `0.15` (15% darkening)
- **Shape:** Matches LCD rounded rectangle (4pt radius)
- **Hard Edge:** 4% transition zone (0.48 - 0.52)
- **Direction:** Top-leading → Bottom-trailing

## Customization Options

To adjust the mask:

**Change darkness:**
```swift
Color.black.opacity(0.20)  // Darker (20%)
Color.black.opacity(0.10)  // Lighter (10%)
```

**Change coverage:**
```swift
location: 0.40  // Covers 40% (less)
location: 0.55  // Covers 55% (more)
```

**Change angle:**
```swift
startPoint: .top, endPoint: .bottom           // Horizontal split
startPoint: .leading, endPoint: .trailing     // Vertical split
startPoint: .topTrailing, endPoint: .bottomLeading  // Opposite diagonal
```

**Softer transition:**
```swift
.init(color: Color.black.opacity(0.15), location: 0.45),  // Start fade
.init(color: Color.clear, location: 0.55)                  // End fade
// Creates 10% gradient transition instead of hard edge
```

## Visual Comparison

**Before:**
- Flat LCD screen
- Uniform lighting
- Less dimensional

**After:**
- Diagonal shadow overlay
- Simulated viewing angle effect
- More realistic LCD appearance
- Enhanced depth perception

## Files Modified

```
SalaryCounterWidget/SalaryCounterWidgetView.swift:
  - Added diagonal mask overlay to LCD screen RoundedRectangle
  - Using LinearGradient with gradient stops for hard edge
```

## Testing

Test the visual effect:
1. [ ] Mask covers approximately half the LCD screen
2. [ ] Diagonal line runs from top-left to bottom-right
3. [ ] Transition is sharp (not blurry)
4. [ ] Text remains readable on both halves
5. [ ] Effect is subtle (not too dark)
6. [ ] Works with all 4 themes
7. [ ] Maintains rounded corners (4pt radius)

---

**Updated:** 2026-01-31
**Feature:** Diagonal LCD mask overlay
**Effect:** Top-left darkening for depth
**Opacity:** 15% black
