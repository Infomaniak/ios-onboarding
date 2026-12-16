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

import CoreGraphics

enum OnboardingLayout {
    enum Padding {
        static let small: CGFloat = 12
        static let large: CGFloat = 24
    }

    // Same inset as the former UIKit cell: 8 margin + 16 container + 12 bottom view
    static let slideBottomViewHorizontalPadding: CGFloat = 36
    /// Below this height the illustration is hidden instead of being squeezed (landscape)
    static let illustrationMinHeight: CGFloat = 200
    static let illustrationMaxWidth: CGFloat = 300
    static let pageIndicatorDotSize: CGFloat = 8
    static let bottomViewAnimationDuration: Double = 0.25
}
