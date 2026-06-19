//
//  PageIndicator.swift
//  Onboarding Screens
//
//  Created by IT-SSP on 19/06/26.
//

import SwiftUI

struct PageIndicator: View {
    let pageCount: Int
    let currentIndex: Int
    let dragProgress: CGFloat
    let activeColor: Color
    let inactiveColor: Color

    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<pageCount, id: \.self) { index in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(inactiveColor)
                        .frame(width: indicatorWidth(for: index), height: 8)

                    if index == currentIndex {
                        Capsule()
                            .fill(activeColor)
                            .matchedGeometryEffect(id: "activeIndicator", in: namespace)
                            .frame(width: indicatorWidth(for: index), height: 8)
                    }
                }
                .animation(.spring(response: 0.38, dampingFraction: 0.82), value: currentIndex)
                .animation(.interactiveSpring(response: 0.22, dampingFraction: 0.9), value: dragProgress)
            }
        }
        .padding(8)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay {
            Capsule()
                .stroke(.white.opacity(0.22), lineWidth: 1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(currentIndex + 1) of \(pageCount)")
    }

    private func indicatorWidth(for index: Int) -> CGFloat {
        let interactiveProgress = CGFloat(index - currentIndex) + dragProgress
        let closeness = max(0, 1 - abs(interactiveProgress))
        return 8 + closeness * 24
    }
}
