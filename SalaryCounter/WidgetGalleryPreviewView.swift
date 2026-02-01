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

    var body: some View {
        VStack(spacing: 24) {
            // Widget Name
            Text(NSLocalizedString(widgetName, comment: ""))
                .font(.system(size: 28, weight: .semibold))
                .foregroundColor(.primary)
                .padding(.top, 32)

            Spacer()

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
                widgetFace: WidgetFace(id: widgetName))
            )
            .frame(width: 200, height: 200)
            .background(
                LinearGradient(
                    colors: WidgetBackground.defaultColorsForWidgetFace(widgetName),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(28)
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)

            Spacer()

            // Add to My Widget Button
            Button(action: {
                addToMyWidget()
            }) {
                Text("Add to My Widget")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.blue)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .background(Color(.systemBackground))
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

        // Add widget and dismiss
        onAddWidget()
        presentationMode.wrappedValue.dismiss()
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
