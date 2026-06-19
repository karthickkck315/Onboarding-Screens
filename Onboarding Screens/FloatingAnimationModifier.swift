//
//  FloatingAnimationModifier.swift
//  Onboarding Screens
//
//  Created by IT-SSP on 19/06/26.
//

import SwiftUI

struct FloatingAnimationModifier: ViewModifier {
    let amplitude: CGFloat
    let duration: Double
    let rotation: Double
    let phase: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        TimelineView(.animation(minimumInterval: 1.0 / 120.0, paused: reduceMotion)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            let wave = reduceMotion ? CGFloat(0) : CGFloat(sin(((time + phase) / duration) * .pi * 2))
            let counterWave = reduceMotion ? CGFloat(0) : CGFloat(cos(((time + phase) / (duration * 1.28)) * .pi * 2))

            content
                .offset(x: counterWave * amplitude * 0.34, y: wave * amplitude)
                .rotationEffect(.degrees(counterWave * rotation))
        }
    }
}

extension View {
    func floatingAnimation(
        amplitude: CGFloat = 10,
        duration: Double = 6,
        rotation: Double = 2,
        phase: Double = 0
    ) -> some View {
        modifier(
            FloatingAnimationModifier(
                amplitude: amplitude,
                duration: duration,
                rotation: rotation,
                phase: phase
            )
        )
    }
}
