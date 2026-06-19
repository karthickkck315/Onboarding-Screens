//
//  OnboardingViewModel.swift
//  Onboarding Screens
//
//  Created by IT-SSP on 19/06/26.
//

import Combine
import SwiftUI
import UIKit

@MainActor
/// View model for page state, drag settling, and completion side effects.
final class OnboardingViewModel: ObservableObject {
    @Published var currentIndex = 0
    @Published var dragTranslation: CGFloat = 0
    @Published var hasCompletedOnboarding = false

    let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Manage Everything in One Place",
            subtitle: "Track, organize, and stay productive effortlessly.",
            assetName: "onboarding_screen_1",
            palette: .purpleProductivity,
            illustration: .productivity
        ),
        OnboardingPage(
            title: "Stay Organized",
            subtitle: "Powerful tools designed to keep your workflow smooth and efficient.",
            assetName: "onboarding_screen_2",
            palette: .blueAnalytics,
            illustration: .analytics
        ),
        OnboardingPage(
            title: "Ready to Begin?",
            subtitle: "Join thousands of users already enjoying the experience.",
            assetName: "onboarding_screen_3",
            palette: .greenLaunch,
            illustration: .launch
        )
    ]

    var isLastPage: Bool {
        currentIndex == pages.count - 1
    }

    func updateDrag(_ translation: CGFloat) {
        dragTranslation = translation
    }

    func settleDrag(_ translation: CGFloat, predictedEndTranslation: CGFloat, width: CGFloat) {
        let threshold = width * 0.18
        let projectedMovement = predictedEndTranslation == 0 ? translation : predictedEndTranslation
        var targetIndex = currentIndex

        if projectedMovement < -threshold {
            targetIndex += 1
        } else if projectedMovement > threshold {
            targetIndex -= 1
        }

        setPage(targetIndex)
    }

    func next() {
        guard !isLastPage else {
            completeOnboarding()
            return
        }

        setPage(currentIndex + 1)
    }

    func previous() {
        setPage(currentIndex - 1)
    }

    func setPage(_ index: Int) {
        let clampedIndex = min(max(index, 0), pages.count - 1)
        withAnimation(.spring(response: 0.56, dampingFraction: 0.84, blendDuration: 0.12)) {
            currentIndex = clampedIndex
            dragTranslation = 0
        }
    }

    func relativeProgress(for pageIndex: Int, width: CGFloat) -> CGFloat {
        guard width > 0 else { return 0 }
        return CGFloat(pageIndex - currentIndex) - (dragTranslation / width)
    }

    func completeOnboarding() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred(intensity: 0.9)

        withAnimation(.spring(response: 0.5, dampingFraction: 0.82)) {
            hasCompletedOnboarding = true
        }
    }
}
