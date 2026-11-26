/*
 Infomaniak Onboarding - iOS
 Copyright (C) 2026 Infomaniak Network SA

 This program is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 This program is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import SwiftUI

struct SlideView: View {
    let slide: Slide
    let isCurrent: Bool

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    var body: some View {
        GeometryReader { proxy in
            // The carousel cell is full-bleed: safe areas are applied here, where the
            // UIKit constraints applied, so the wave can bleed under the status bar.
            let geometry = SlideGeometry(
                containerSize: proxy.size,
                safeAreaInsets: proxy.safeAreaInsets,
                dynamicTypeSize: dynamicTypeSize,
                horizontalSizeClass: horizontalSizeClass,
                verticalSizeClass: verticalSizeClass
            )

            ZStack(alignment: .top) {
                decorativeContent(geometry)
                    .opacity(geometry.isIllustrationVisible ? 1 : 0)
                    .allowsHitTesting(geometry.isIllustrationVisible)
                    .accessibilityHidden(true)

                slide.bottomView
                    .padding(geometry.bottomViewHorizontalPadding)
                    .padding(.bottom, OnboardingLayout.Padding.extraLarge)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .safeAreaInset(edge: .top, spacing: 0) {
                        Color.clear.frame(height: geometry.bottomViewTopInset)
                    }
            }
        }
        .ignoresSafeArea(.container)
    }

    /// The wave and the illustration are purely decorative: they are masked — not removed,
    /// to keep the animation identity — when the bottom view needs the space.
    private func decorativeContent(_ geometry: SlideGeometry) -> some View {
        ZStack(alignment: .top) {
            SlideBackgroundView(
                image: slide.backgroundImage,
                tintColor: slide.backgroundImageTintColor,
                height: geometry.backgroundHeight
            )

            SlideIllustrationView(content: slide.content, isCurrent: isCurrent)
                .frame(
                    width: geometry.illustrationSize.width,
                    height: geometry.illustrationSize.height,
                    alignment: .bottom
                )
                .padding(.top, geometry.illustrationTopInset)
                .padding(geometry.illustrationHorizontalInsets)
        }
    }
}

#Preview {
    SlideView(
        slide: Slide(
            backgroundImage: Image(systemName: "rectangle.fill"),
            backgroundImageTintColor: .blue,
            content: .illustration(Image(systemName: "envelope.fill")),
            bottomView: Text(verbatim: "Preview")
        ),
        isCurrent: true
    )
}
