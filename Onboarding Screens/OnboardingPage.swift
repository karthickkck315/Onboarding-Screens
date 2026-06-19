//
//  OnboardingPage.swift
//  Onboarding Screens
//
//  Created by IT-SSP on 19/06/26.
//

import SwiftUI

/// Static content and visual styling for one onboarding page.
struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let assetName: String
    let palette: OnboardingPalette
    let illustration: IllustrationStyle

    enum IllustrationStyle {
        case productivity
        case analytics
        case launch
    }
}

struct OnboardingPalette {
    let colors: [Color]
    let accent: Color
    let secondaryAccent: Color
    let foreground: Color
    let foregroundSecondary: Color

    static let purpleProductivity = OnboardingPalette(
        colors: [
            Color(red: 0.20, green: 0.08, blue: 0.48),
            Color(red: 0.48, green: 0.20, blue: 0.86),
            Color(red: 0.93, green: 0.52, blue: 0.98)
        ],
        accent: Color(red: 0.79, green: 0.50, blue: 1.00),
        secondaryAccent: Color(red: 0.37, green: 0.88, blue: 1.00),
        foreground: .white,
        foregroundSecondary: Color.white.opacity(0.78)
    )

    static let blueAnalytics = OnboardingPalette(
        colors: [
            Color(red: 0.02, green: 0.18, blue: 0.45),
            Color(red: 0.05, green: 0.44, blue: 0.93),
            Color(red: 0.46, green: 0.86, blue: 1.00)
        ],
        accent: Color(red: 0.47, green: 0.85, blue: 1.00),
        secondaryAccent: Color(red: 0.80, green: 0.92, blue: 1.00),
        foreground: .white,
        foregroundSecondary: Color.white.opacity(0.78)
    )

    static let greenLaunch = OnboardingPalette(
        colors: [
            Color(red: 0.01, green: 0.25, blue: 0.18),
            Color(red: 0.02, green: 0.56, blue: 0.37),
            Color(red: 0.64, green: 0.96, blue: 0.69)
        ],
        accent: Color(red: 0.57, green: 0.94, blue: 0.60),
        secondaryAccent: Color(red: 1.00, green: 0.86, blue: 0.42),
        foreground: .white,
        foregroundSecondary: Color.white.opacity(0.78)
    )
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let index: Int
    let isActive: Bool
    let relativeProgress: CGFloat
    let namespace: Namespace.ID

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showContent = false

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let topSpacing = max(size.height * 0.09, proxy.safeAreaInsets.top + 30)

            ZStack {
                ParallaxContainer(progress: relativeProgress, depth: 18) {
                    OnboardingBackground(page: page)
                }
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer(minLength: topSpacing)

                    ParallaxContainer(progress: relativeProgress, depth: -42) {
                        IllustrationStage(page: page, isActive: isActive)
                            .frame(width: min(size.width * 0.82, 340), height: min(size.height * 0.43, 390))
                            .scaleEffect(showContent ? 1 : 0.92)
                            .opacity(showContent ? 1 : 0)
                    }
                    .padding(.bottom, 18)

                    Text(page.title)
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .minimumScaleFactor(0.78)
                        .foregroundStyle(page.palette.foreground)
                        .shadow(color: .black.opacity(0.18), radius: 18, y: 10)
                        .matchedGeometryEffect(id: "title-\(index)", in: namespace)
                        .opacity(showContent ? 1 : 0)
                        .offset(y: showContent ? 0 : 16)
                        .padding(.horizontal, 28)

                    Text(page.subtitle)
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .foregroundStyle(page.palette.foregroundSecondary)
                        .opacity(showContent ? 1 : 0)
                        .offset(y: showContent ? 0 : 18)
                        .padding(.horizontal, 36)
                        .padding(.top, 14)

                    Spacer(minLength: max(size.height * 0.24, 190))
                }
            }
            .onAppear {
                runEntrance()
            }
            .onChange(of: isActive) { _, newValue in
                if newValue {
                    runEntrance()
                } else {
                    showContent = false
                }
            }
        }
    }

    private func runEntrance() {
        guard isActive else { return }

        if reduceMotion {
            showContent = true
            return
        }

        showContent = false

        withAnimation(.spring(response: 0.68, dampingFraction: 0.82).delay(0.08)) {
            showContent = true
        }
    }
}

private struct OnboardingBackground: View {
    let page: OnboardingPage

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 120.0)) { context in
            let time = context.date.timeIntervalSinceReferenceDate

            LinearGradient(
                colors: page.palette.colors,
                startPoint: UnitPoint(x: 0.12 + CGFloat(0.05 * sin(time * 0.18)), y: 0.02),
                endPoint: UnitPoint(x: 0.92, y: 0.92 + CGFloat(0.04 * cos(time * 0.16)))
            )
            .overlay {
                GeometryReader { proxy in
                    ZStack {
                        Circle()
                            .strokeBorder(.white.opacity(0.15), lineWidth: 1)
                            .frame(width: proxy.size.width * 0.58)
                            .offset(x: -proxy.size.width * 0.28, y: -proxy.size.height * 0.26)
                            .floatingAnimation(amplitude: 12, duration: 8, rotation: 3)

                        Circle()
                            .fill(page.palette.accent.opacity(0.18))
                            .frame(width: proxy.size.width * 0.42)
                            .blur(radius: 18)
                            .offset(x: proxy.size.width * 0.30, y: -proxy.size.height * 0.18)
                            .floatingAnimation(amplitude: 18, duration: 9, rotation: -2)

                        ForEach(0..<18, id: \.self) { particle in
                            Circle()
                                .fill(.white.opacity(particle.isMultiple(of: 3) ? 0.34 : 0.18))
                                .frame(width: CGFloat(3 + (particle % 4)))
                                .position(
                                    x: proxy.size.width * CGFloat((particle * 37) % 100) / 100,
                                    y: proxy.size.height * CGFloat((particle * 53) % 100) / 100
                                )
                                .offset(
                                    x: CGFloat(sin(time * 0.55 + Double(particle)) * 8),
                                    y: CGFloat(cos(time * 0.46 + Double(particle)) * 10)
                                )
                        }
                    }
                }
            }
        }
    }
}

private struct IllustrationStage: View {
    let page: OnboardingPage
    let isActive: Bool

    var body: some View {
        ZStack {
            switch page.illustration {
            case .productivity:
                ProductivityIllustration(page: page)
            case .analytics:
                AnalyticsIllustration(page: page)
            case .launch:
                LaunchIllustration(page: page)
            }
        }
        .accessibilityHidden(true)
    }
}

private struct ProductivityIllustration: View {
    let page: OnboardingPage

    var body: some View {
        ZStack {
            FloatingGlassCard(width: 148, height: 72) {
                Label("Sprint planning", systemImage: "checkmark.circle.fill")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .offset(x: -86, y: -118)
            .floatingAnimation(amplitude: 13, duration: 5.5, rotation: -3)

            FloatingGlassCard(width: 132, height: 62) {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.fill")
                    Text("42 done")
                }
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(page.palette.secondaryAccent)
            }
            .offset(x: 92, y: -60)
            .floatingAnimation(amplitude: 16, duration: 6.8, rotation: 4)

            HeroAssetImage(name: page.assetName)
                .frame(width: 206, height: 410)
                .floatingAnimation(amplitude: 10, duration: 6.2, rotation: 2)

            FloatingGlassCard(width: 150, height: 78) {
                VStack(alignment: .leading, spacing: 8) {
                    Capsule().fill(page.palette.accent).frame(width: 72, height: 7)
                    Capsule().fill(.white.opacity(0.72)).frame(width: 104, height: 7)
                    Capsule().fill(.white.opacity(0.36)).frame(width: 84, height: 7)
                }
            }
            .offset(x: -78, y: 136)
            .floatingAnimation(amplitude: 12, duration: 7.4, rotation: 3)
        }
    }
}

private struct AnalyticsIllustration: View {
    let page: OnboardingPage

    var body: some View {
        ZStack {
            FloatingGlassCard(width: 210, height: 152) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("Revenue")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                        Spacer()
                        Image(systemName: "arrow.up.right")
                    }
                    .foregroundStyle(.white)

                    HStack(alignment: .bottom, spacing: 9) {
                        ForEach([CGFloat(0.45), 0.68, 0.52, 0.84, 0.72, 0.96], id: \.self) { value in
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(page.palette.secondaryAccent.opacity(0.88))
                                .frame(width: 17, height: 76 * value)
                        }
                    }
                }
            }
            .offset(x: -34, y: -116)
            .floatingAnimation(amplitude: 12, duration: 6.5, rotation: -2)

            HeroAssetImage(name: page.assetName)
                .frame(width: 210, height: 420)
                .offset(x: 42, y: 24)
                .floatingAnimation(amplitude: 9, duration: 7.0, rotation: 1.5)

            FloatingGlassCard(width: 166, height: 68) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle().fill(page.palette.accent.opacity(0.28))
                        Image(systemName: "bell.badge.fill")
                            .foregroundStyle(.white)
                    }
                    .frame(width: 38, height: 38)

                    VStack(alignment: .leading, spacing: 5) {
                        Capsule().fill(.white.opacity(0.86)).frame(width: 82, height: 7)
                        Capsule().fill(.white.opacity(0.42)).frame(width: 58, height: 7)
                    }
                }
            }
            .offset(x: -90, y: 128)
            .floatingAnimation(amplitude: 15, duration: 5.8, rotation: 3)

            Circle()
                .trim(from: 0.08, to: 0.86)
                .stroke(page.palette.secondaryAccent.opacity(0.9), style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .frame(width: 86, height: 86)
                .rotationEffect(.degrees(-24))
                .offset(x: 118, y: -126)
                .floatingAnimation(amplitude: 11, duration: 8.0, rotation: -5)
        }
    }
}

private struct LaunchIllustration: View {
    let page: OnboardingPage

    var body: some View {
        ZStack {
            ForEach(0..<10, id: \.self) { star in
                Image(systemName: star.isMultiple(of: 2) ? "sparkle" : "star.fill")
                    .font(.system(size: CGFloat(12 + star % 4 * 4), weight: .bold))
                    .foregroundStyle(star.isMultiple(of: 3) ? page.palette.secondaryAccent : .white.opacity(0.86))
                    .offset(
                        x: CGFloat([-132, -94, -38, 34, 96, 128, -118, -62, 72, 118][star]),
                        y: CGFloat([-152, -80, -130, -162, -94, -28, 72, 136, 116, 72][star])
                    )
                    .floatingAnimation(amplitude: CGFloat(7 + star % 4), duration: Double(4 + star % 5), rotation: Double(star * 4))
            }

            HeroAssetImage(name: page.assetName)
                .frame(width: 214, height: 428)
                .floatingAnimation(amplitude: 12, duration: 6.4, rotation: -1.5)

            FloatingGlassCard(width: 120, height: 62) {
                HStack(spacing: 8) {
                    Image(systemName: "trophy.fill")
                        .foregroundStyle(page.palette.secondaryAccent)
                    Text("Pro")
                        .foregroundStyle(.white)
                        .font(.system(size: 18, weight: .black, design: .rounded))
                }
            }
            .offset(x: -102, y: -94)
            .floatingAnimation(amplitude: 14, duration: 5.6, rotation: -4)

            FloatingGlassCard(width: 132, height: 64) {
                Label("Level up", systemImage: "medal.fill")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .offset(x: 94, y: 124)
            .floatingAnimation(amplitude: 13, duration: 6.9, rotation: 4)
        }
    }
}

private struct HeroAssetImage: View {
    let name: String

    var body: some View {
        Image(name)
            .resizable()
            .scaledToFit()
            .shadow(color: .black.opacity(0.26), radius: 30, x: 0, y: 24)
            .shadow(color: .white.opacity(0.12), radius: 8, x: 0, y: -6)
    }
}

private struct FloatingGlassCard<Content: View>: View {
    let width: CGFloat
    let height: CGFloat
    let content: Content

    init(width: CGFloat, height: CGFloat, @ViewBuilder content: () -> Content) {
        self.width = width
        self.height = height
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .frame(width: width, height: height)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(.white.opacity(0.28), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.18), radius: 24, x: 0, y: 14)
    }
}
