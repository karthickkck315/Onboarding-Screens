//
//  ParallaxContainer.swift
//  Onboarding Screens
//
//  Created by IT-SSP on 19/06/26.
//

import SwiftUI

/// Applies drag-aware parallax, fade, and scale to layered page content.
struct ParallaxContainer<Content: View>: View {
    let progress: CGFloat
    let depth: CGFloat
    let content: Content

    init(progress: CGFloat, depth: CGFloat, @ViewBuilder content: () -> Content) {
        self.progress = progress
        self.depth = depth
        self.content = content()
    }

    var body: some View {
        content
            .offset(x: progress * depth)
            .scaleEffect(1 - min(abs(progress) * 0.035, 0.06))
            .opacity(1 - min(abs(progress) * 0.18, 0.26))
            .animation(.interactiveSpring(response: 0.36, dampingFraction: 0.88), value: progress)
    }
}
