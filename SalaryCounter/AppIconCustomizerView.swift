//
//  AppIconCustomizerView.swift
//  SalaryCounter
//
//  Created for custom app icon feature
//

import SwiftUI

struct AppIconCustomizerView: View {
    @ObservedObject var storeManager: StoreManager
    @StateObject private var iconManager = AppIconManager.shared
    @State private var selectedIcon: AppIcon
    @State private var showPaywall = false
    @State private var isChangingIcon = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.colorScheme) var colorScheme
    @AppStorage("hasPremiumAccess", store: UserDefaults(suiteName: "group.salarycounter")) var hasPremiumAccess: Bool = false

    init(storeManager: StoreManager) {
        self.storeManager = storeManager
        _selectedIcon = State(initialValue: AppIconManager.shared.currentIcon)
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: 60)

                    // Large app icon preview
                    iconPreview
                        .padding(.bottom, 80)

                    // Symbol grid (4x2)
                    symbolGrid
                        .padding(.horizontal, 40)

                    Spacer()

                    // Change button
                    changeIconButton
                        .padding(.horizontal, 100)
                        .padding(.bottom, 60)
                }
            }
         
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(storeManager: storeManager, showStorePayWall: $showPaywall)
        }
        .alert("Icon Change Failed", isPresented: $showErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Subviews

    private var iconPreview: some View {
        Image(selectedIcon.previewImageName)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 100, height: 100)
            .cornerRadius(22)
            .shadow(color: colorScheme == .dark ? Color.black.opacity(0.5) : Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
    }

    private var symbolGrid: some View {
        let symbols: [AppIcon] = [.default, .icon1, .icon2, .icon3, .icon4, .icon5, .icon6, .icon7]

        return VStack(spacing: 24) {
            HStack(spacing: 32) {
                ForEach(symbols.prefix(4), id: \.self) { icon in
                    symbolButton(for: icon)
                }
            }

            HStack(spacing: 32) {
                ForEach(symbols.suffix(4), id: \.self) { icon in
                    symbolButton(for: icon)
                }
            }
        }
    }

    private func symbolButton(for icon: AppIcon) -> some View {
        let isSelected = selectedIcon == icon
        let isLocked = icon.requiresPremium && !hasPremiumAccess

        return ZStack {
            // Selection indicator (grey circle)
            if isSelected {
                Circle()
                    .fill(colorScheme == .dark ? Color.white.opacity(0.15) : Color.gray.opacity(0.2))
                    .frame(width: 48, height: 48)
            }

            // Symbol image
            Image(icon.symbolImageName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 32, height: 32)
                .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
                .opacity(isLocked ? 0.4 : 1.0)

            // Lock overlay for premium icons
            if isLocked {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Image(systemName: "lock.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.white)
                            .padding(3)
                            .background(Circle().fill(colorScheme == .dark ? Color.white.opacity(0.3) : Color.black.opacity(0.6)))
                    }
                }
                .frame(width: 32, height: 32)
            }
        }
        .frame(width: 48, height: 48)
        .onTapGesture {
            handleSymbolTap(icon)
        }
    }

    private var changeIconButton: some View {
        let isCurrentIcon = selectedIcon == iconManager.currentIcon
        let buttonBackground = isCurrentIcon ? Color.gray : Color.primary

        return Button(action: {
            changeIcon()
        }) {
            Text(NSLocalizedString("Change App Icon", comment: ""))
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .black : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(buttonBackground)
                .cornerRadius(16)
        }
        .disabled(isCurrentIcon || isChangingIcon)
        .opacity(isCurrentIcon || isChangingIcon ? 0.6 : 1.0)
    }



    // MARK: - Actions

    private func handleSymbolTap(_ icon: AppIcon) {
        if icon.requiresPremium && !hasPremiumAccess {
            showPaywall = true
        } else {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedIcon = icon
            }
        }
    }

    private func changeIcon() {
        isChangingIcon = true

        iconManager.setIcon(selectedIcon, hasPremiumAccess: hasPremiumAccess) { result in
            DispatchQueue.main.async {
                isChangingIcon = false

                switch result {
                case .success:
                    // Haptic feedback
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.success)

                case .failure(let error):
                    print("Failed to change icon: \(error)")
                    switch error {
                    case .premiumRequired:
                        errorMessage = "This icon requires premium access."
                    case .changeNotSupported:
                        errorMessage = "Changing app icons is not supported on this device."
                    case .changeFailed(let underlyingError):
                        errorMessage = "Failed to change icon: \(underlyingError.localizedDescription)"
                    }
                    showErrorAlert = true
                }
            }
        }
    }
}

// MARK: - Preview
#Preview("Light Mode") {
    AppIconCustomizerView(storeManager: StoreManager())
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    AppIconCustomizerView(storeManager: StoreManager())
        .preferredColorScheme(.dark)
}
