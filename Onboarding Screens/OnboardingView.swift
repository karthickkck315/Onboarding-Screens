//
//  OnboardingView.swift
//  Onboarding Screens
//
//  Created by IT-SSP on 19/06/26.
//

import SwiftUI
import UIKit

/// Hosts the onboarding flow and coordinates interactive page swipes.
struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @Namespace private var pageNamespace

    var body: some View {
        ZStack {
            LinearGradient(
                colors: viewModel.pages[viewModel.currentIndex].palette.colors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.32), value: viewModel.currentIndex)

            GeometryReader { proxy in
                let width = max(proxy.size.width, 1)

                ZStack(alignment: .bottom) {
                    HStack(spacing: 0) {
                        ForEach(Array(viewModel.pages.enumerated()), id: \.element.id) { index, page in
                            OnboardingPageView(
                                page: page,
                                index: index,
                                isActive: index == viewModel.currentIndex,
                                relativeProgress: viewModel.relativeProgress(for: index, width: width),
                                namespace: pageNamespace
                            )
                            .frame(width: width, height: proxy.size.height)
                        }
                    }
                    .offset(x: -CGFloat(viewModel.currentIndex) * width + viewModel.dragTranslation)
                    .animation(.interactiveSpring(response: 0.52, dampingFraction: 0.86, blendDuration: 0.08), value: viewModel.currentIndex)
                    .animation(.interactiveSpring(response: 0.24, dampingFraction: 0.9, blendDuration: 0.04), value: viewModel.dragTranslation)
                    .gesture(
                        DragGesture(minimumDistance: 12, coordinateSpace: .local)
                            .onChanged { value in
                                let resistance = resistedDrag(value.translation.width, width: width)
                                viewModel.updateDrag(resistance)
                            }
                            .onEnded { value in
                                viewModel.settleDrag(
                                    value.translation.width,
                                    predictedEndTranslation: value.predictedEndTranslation.width,
                                    width: width
                                )
                            }
                    )

                    VStack(spacing: 18) {
                        PageIndicator(
                            pageCount: viewModel.pages.count,
                            currentIndex: viewModel.currentIndex,
                            dragProgress: -viewModel.dragTranslation / width,
                            activeColor: viewModel.pages[viewModel.currentIndex].palette.foreground,
                            inactiveColor: viewModel.pages[viewModel.currentIndex].palette.foreground.opacity(0.25)
                        )

                        NavigationButtons(
                            mode: navigationMode,
                            nextTitle: viewModel.isLastPage ? "Get Started" : "Next",
                            accentColor: viewModel.pages[viewModel.currentIndex].palette.accent,
                            previousAction: viewModel.previous,
                            nextAction: viewModel.next
                        )
                        .frame(maxWidth: min(width - 44, 390))
                    }
                    .frame(maxWidth: min(width - 44, 390))
                    .position(
                        x: width / 2,
                        y: proxy.size.height - max(proxy.safeAreaInsets.bottom + 84, 112)
                    )
                    .zIndex(2)
                }
                .overlay {
                    if viewModel.hasCompletedOnboarding {
                        CompletionView()
                            .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    }
                }
            }
        }
    }

    private var navigationMode: NavigationButtons.Mode {
        switch viewModel.currentIndex {
        case 0:
            return .nextOnly
        case viewModel.pages.count - 1:
            return .getStartedOnly
        default:
            return .previousAndNext
        }
    }

    private func resistedDrag(_ translation: CGFloat, width: CGFloat) -> CGFloat {
        let isDraggingPastFirstPage = viewModel.currentIndex == 0 && translation > 0
        let isDraggingPastLastPage = viewModel.currentIndex == viewModel.pages.count - 1 && translation < 0

        if isDraggingPastFirstPage || isDraggingPastLastPage {
            return translation * 0.28
        }

        return translation
    }
}

private struct NavigationButtons: View {
    enum Mode {
        case nextOnly
        case previousAndNext
        case getStartedOnly
    }

    let mode: Mode
    let nextTitle: String
    let accentColor: Color
    let previousAction: () -> Void
    let nextAction: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isNextPressed = false
    @State private var isPreviousPressed = false

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 120.0, paused: reduceMotion)) { context in
            let pulse = reduceMotion ? CGFloat(1) : CGFloat(1 + sin(context.date.timeIntervalSinceReferenceDate * 2.4) * 0.018)

            HStack(spacing: 12) {
                if mode == .previousAndNext {
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.65)
                        previousAction()
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 15, weight: .bold))

                            Text("Previous")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                        }
                        .foregroundStyle(.white.opacity(0.95))
                        .frame(width: 132, height: 58)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 29, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 29, style: .continuous)
                                .stroke(.white.opacity(0.28), lineWidth: 1)
                        }
                        .scaleEffect(isPreviousPressed ? 0.97 : 1)
                    }
                    .buttonStyle(.plain)
                    .simultaneousGesture(pressGesture(isPressed: $isPreviousPressed))
                }

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.75)
                    nextAction()
                } label: {
                    HStack(spacing: 10) {
                        Text(nextTitle)
                            .font(.system(size: 18, weight: .bold, design: .rounded))

                        Image(systemName: "arrow.right")
                            .font(.system(size: 17, weight: .bold))
                    }
                    .foregroundStyle(.black.opacity(0.86))
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        LinearGradient(
                            colors: [.white, accentColor.opacity(0.92)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 29, style: .continuous)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 29, style: .continuous)
                            .stroke(.white.opacity(0.65), lineWidth: 1)
                    }
                    .shadow(color: accentColor.opacity(0.38), radius: 22, x: 0, y: 14)
                    .scaleEffect(isNextPressed ? 0.97 : pulse)
                }
                .buttonStyle(.plain)
                .simultaneousGesture(pressGesture(isPressed: $isNextPressed))
            }
            .padding(8)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 37, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 37, style: .continuous)
                    .stroke(.white.opacity(0.22), lineWidth: 1)
            }
        }
    }

    private func pressGesture(isPressed: Binding<Bool>) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { _ in
                withAnimation(.spring(response: 0.22, dampingFraction: 0.74)) {
                    isPressed.wrappedValue = true
                }
            }
            .onEnded { _ in
                withAnimation(.spring(response: 0.36, dampingFraction: 0.72)) {
                    isPressed.wrappedValue = false
                }
            }
    }
}

private struct CompletionView: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()

            VStack(spacing: 18) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 72, weight: .semibold))
                    .foregroundStyle(.green)

                Text("You're all set")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("The onboarding flow is complete.")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.72))
            }
            .padding(28)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .padding(28)
        }
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
    }
}
