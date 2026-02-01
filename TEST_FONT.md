# Testing Ark Pixel Font

## Issue Found
The font file name (`ark-pixel-10px-monospaced-zh_cn.otf`) is different from the actual font family name.

**Correct Font Name:** `Ark Pixel 10px M zh_cn`

## Font Names
From the OTF file:
- **Family Name**: Ark Pixel 10px M zh_cn
- **PostScript Name**: Ark-Pixel-10px-M-zh_cn-Regular
- **Full Name**: Ark Pixel 10px M zh_cn Regular

## How to Test Font in Xcode

### Method 1: Print All Available Fonts
Add this code to your ContentView or any view:

```swift
init() {
    // Print all available fonts
    for family in UIFont.familyNames.sorted() {
        print("Family: \(family)")
        let names = UIFont.fontNames(forFamilyName: family)
        for name in names {
            print("  - \(name)")
        }
    }
}
```

### Method 2: Create a Test View
Create a new SwiftUI view to test the font:

```swift
struct FontTestView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Testing Ark Pixel Font")
                .font(.system(size: 16))

            Text("$56.75")
                .font(.custom("Ark Pixel 10px M zh_cn", size: 34))
                .foregroundColor(.black)

            Text("If this looks pixelated, font works!")
                .font(.system(size: 12))
                .foregroundColor(.gray)
        }
        .padding()
    }
}
```

### Method 3: Check Font Registration
In your AppDelegate or Scene, verify fonts are loaded:

```swift
if let fontURL = Bundle.main.url(forResource: "ark-pixel-10px-monospaced-zh_cn", withExtension: "otf") {
    CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, nil)
    print("✅ Font registered successfully")
} else {
    print("❌ Font file not found")
}
```

## Fixed Code
The font name in code has been updated from:
```swift
// ❌ WRONG (file name)
.font(.custom("ark-pixel-10px-monospaced-zh_cn", size: 34))

// ✅ CORRECT (font family name)
.font(.custom("Ark Pixel 10px M zh_cn", size: 34))
```

## Verification Checklist
- [ ] Font file added to Xcode project
- [ ] Font file added to both targets (MotivCount, SalaryCounterWidgetExtension)
- [ ] Font listed in Info.plist for both targets
- [ ] Using correct font name: "Ark Pixel 10px M zh_cn"
- [ ] Clean build and rebuild (Cmd+Shift+K then Cmd+B)
- [ ] Test on simulator/device

## Common Issues

### Font doesn't render
1. Check Info.plist has correct file name: `ark-pixel-10px-monospaced-zh_cn.otf`
2. Check code uses correct font family name: `Ark Pixel 10px M zh_cn`
3. Verify font is added to target membership
4. Clean build folder

### Font renders as system font
- Font name is incorrect in code
- Font not registered properly
- Use the print method above to find the exact font name

## Current Status
✅ Font name fixed in SalaryCounterWidgetView.swift
✅ All 4 instances updated to use "Ark Pixel 10px M zh_cn"

Next: Clean build and test!
