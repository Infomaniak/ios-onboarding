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

/// Pure geometry of a slide, reproducing the historical UIKit onboarding layout
/// (`SlideCollectionViewCell.xib`). The slide container is expected to be full-bleed:
/// safe areas are read from the `GeometryProxy` and applied where the UIKit
/// constraints applied. Purely computed, so it can be unit tested without SwiftUI.
struct SlideGeometry {
    /// Height of the wave displayed behind the illustration
    let backgroundHeight: CGFloat
    /// Size of the illustration, hanging `Padding.large` below the wave
    let illustrationSize: CGSize
    /// Space kept above the illustration, under the header owned by the parent
    let illustrationTopInset: CGFloat
    /// Horizontal insets keeping the illustration within the safe area
    let illustrationHorizontalInsets: EdgeInsets
    /// Whether the wave and the illustration are displayed
    let isIllustrationVisible: Bool
    /// Space reserved above the bottom view: the wave and its gap, or the header space when the decoration is hidden
    let bottomViewTopInset: CGFloat
    /// Horizontal padding of the bottom view: safe area plus `Padding.small`
    let bottomViewHorizontalPadding: EdgeInsets

    init(
        containerSize: CGSize,
        safeAreaInsets: EdgeInsets,
        dynamicTypeSize: DynamicTypeSize,
        horizontalSizeClass: UserInterfaceSizeClass?,
        verticalSizeClass: UserInterfaceSizeClass?
    ) {
        backgroundHeight = containerSize.height * OnboardingLayout.backgroundImageHeightRatio

        illustrationTopInset = safeAreaInsets.top + OnboardingLayout.illustrationTopInset
        let illustrationHeight = max(backgroundHeight + OnboardingLayout.Padding.large - illustrationTopInset, 0)
        let safeWidth = containerSize.width - safeAreaInsets.leading - safeAreaInsets.trailing
        let illustrationWidth = max(
            min(
                containerSize.width * OnboardingLayout.illustrationWidthRatio,
                safeWidth - 2 * OnboardingLayout.Padding.large,
                OnboardingLayout.illustrationMaxWidth
            ),
            0
        )
        illustrationSize = CGSize(width: illustrationWidth, height: illustrationHeight)
        illustrationHorizontalInsets = EdgeInsets(
            top: 0,
            leading: safeAreaInsets.leading,
            bottom: 0,
            trailing: safeAreaInsets.trailing
        )

        // The UIKit xib hides the wave and the animation container in its compact×compact
        // variation, keeping the geometry in place. Here the whole decoration is hidden —
        // masked, not removed, to keep the animation identity — and the bottom view takes
        // back the freed space, which also covers too short screens. Accessibility text
        // sizes hide it too on compact widths, so the text keeps the room it needs.
        isIllustrationVisible = illustrationHeight >= OnboardingLayout.illustrationMinHeight
            && !(horizontalSizeClass == .compact && verticalSizeClass == .compact)
            && !(horizontalSizeClass == .compact && dynamicTypeSize.isAccessibilitySize)

        bottomViewTopInset = isIllustrationVisible
            ? backgroundHeight + OnboardingLayout.Padding.huge
            : illustrationTopInset
        bottomViewHorizontalPadding = EdgeInsets(
            top: 0,
            leading: safeAreaInsets.leading + OnboardingLayout.Padding.small,
            bottom: 0,
            trailing: safeAreaInsets.trailing + OnboardingLayout.Padding.small
        )
    }
}
