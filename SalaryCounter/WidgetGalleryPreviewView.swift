//
//  WidgetGalleryPreviewView.swift
//  SalaryCounter
//
//  Created by Claude on 2026-01-28.
//

import SwiftUI
import WidgetKit

struct WidgetGalleryPreviewView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var earningModel: EarningModel

    let widgetName: String
    let widgetIndex: Int
    let hasPremiumAccess: Bool

    @Binding var selectedWidgetViewList: [String]
    @Binding var startTime: Date
    @Binding var endTime: Date

    var onAddWidget: () -> Void
    var onShowPaywall: () -> Void

    @State private var isAdding: Bool = false
    @State private var showCheckmark: Bool = false

    var body: some View {
        VStack(spacing: 24) {
          
            // Widget Name
            Text(NSLocalizedString(widgetName, comment: ""))
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primary)
                .padding(.top, 100)

          

            // Widget Preview
            SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(
                date: Date(),
                isPremium: hasPremiumAccess,
                isOff: false,
                startTime: startTime,
                endTime: endTime,
                currentEarned: earningModel.currentEarned,
                progress: earningModel.progress,
                showCongratulations: false,
                widgetFace: WidgetFace(id: widgetName),
                forceDefaultTheme: true)
            )
            .frame(width: 158, height: 158)
            .background(
                WidgetTheme.theme1.colors(for: widgetName).backgroundView()
            )
            .cornerRadius(28)
            .scaleEffect(1.5)
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
            .padding(.vertical, 60)



            // Add to My Widget Button
            addButton
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
            Spacer()
        }
        .background(Color(.systemBackground))
    }

    // MARK: - Views
    private var addButton: some View {
        let isAlreadyAdded = selectedWidgetViewList.contains(where: { $0 == widgetName })
        let isPremiumWidget = widgetIndex >= 3
        let needsUpgrade = isPremiumWidget && !hasPremiumAccess

        return Button(action: {
            addToMyWidget()
        }) {
            HStack(spacing: 8) {
                if showCheckmark {
                    Image(systemName: "checkmark")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color("White"))
                        .transition(.scale.combined(with: .opacity))
                } else {
                    // Show lock icon for premium widgets when user is free
                    if needsUpgrade {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color("White"))
                    }

                    Text(isAlreadyAdded ? "Already Added" : "Add to My Widget")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color("White"))
                }
            }
            .frame(minWidth: 200)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(showCheckmark ? Color.green : (isAlreadyAdded ? Color.gray : Color.primary))
            .cornerRadius(14)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: showCheckmark)
        }
        .disabled(isAlreadyAdded || isAdding)
        .opacity(isAlreadyAdded ? 0.6 : 1.0)
    }

    // MARK: - Functions
    private func addToMyWidget() {
        // Check if widget is already added
        if selectedWidgetViewList.contains(where: { $0 == widgetName }) {
            // Widget already exists, just dismiss
            presentationMode.wrappedValue.dismiss()
            return
        }

        // Check if widget is premium (index >= 3) and user doesn't have premium access
        if widgetIndex >= 3 && !hasPremiumAccess {
            onShowPaywall()
            return
        }

        // Start adding animation
        isAdding = true

        // Add widget
        onAddWidget()

        // Show checkmark with animation
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            showCheckmark = true
        }

        // Dismiss sheet after animation completes
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            presentationMode.wrappedValue.dismiss()
        }
    }
}

#Preview {
    WidgetGalleryPreviewView(
        earningModel: EarningModel(),
        widgetName: "Progress Ring",
        widgetIndex: 0,
        hasPremiumAccess: false,
        selectedWidgetViewList: .constant([""]),
        startTime: .constant(Date()),
        endTime: .constant(Date()),
        onAddWidget: {},
        onShowPaywall: {}
    )
}
