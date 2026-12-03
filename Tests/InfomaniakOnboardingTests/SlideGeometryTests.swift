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
import XCTest
@testable import InfomaniakOnboarding

final class SlideGeometryTests: XCTestCase {
    private func geometry(
        width: CGFloat,
        height: CGFloat,
        topInset: CGFloat = 0,
        dynamicTypeSize: DynamicTypeSize = .large,
        horizontalSizeClass: UserInterfaceSizeClass? = .regular,
        verticalSizeClass: UserInterfaceSizeClass? = .regular
    ) -> SlideGeometry {
        SlideGeometry(
            containerSize: CGSize(width: width, height: height),
            safeAreaInsets: EdgeInsets(top: topInset, leading: 0, bottom: 0, trailing: 0),
            dynamicTypeSize: dynamicTypeSize,
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass
        )
    }

    func testPhonePortraitReproducesXibGeometry() {
        let geometry = geometry(width: 390, height: 844, topInset: 59, horizontalSizeClass: .compact)

        XCTAssertEqual(geometry.backgroundHeight, 844 * 0.57, accuracy: 0.01)
        XCTAssertEqual(geometry.illustrationSize.width, 273) // 0.7 × 390, under the 300 cap
        XCTAssertEqual(geometry.illustrationTopInset, 187) // safe area + 128
        XCTAssertEqual(geometry.illustrationSize.height, 844 * 0.57 + 24 - 187, accuracy: 0.01)
        XCTAssertTrue(geometry.isIllustrationVisible)
        XCTAssertEqual(geometry.bottomViewTopInset, 844 * 0.57 + 48, accuracy: 0.01) // wave + 48
        XCTAssertEqual(geometry.bottomViewHorizontalPadding.leading, 12) // safe area + 12
        XCTAssertEqual(geometry.bottomViewHorizontalPadding.trailing, 12)
    }

    func testLandscapeHidesDecorationLikeXibCompactVariation() {
        let geometry = geometry(width: 844, height: 390, horizontalSizeClass: .compact, verticalSizeClass: .compact)

        XCTAssertFalse(geometry.isIllustrationVisible)
        XCTAssertEqual(geometry.bottomViewTopInset, 128) // header space instead of the wave
    }

    func testAccessibilityTextSizesHideDecorationOnCompactWidth() {
        let geometry = geometry(width: 390, height: 844, topInset: 59, dynamicTypeSize: .accessibility1, horizontalSizeClass: .compact)

        XCTAssertFalse(geometry.isIllustrationVisible)
        XCTAssertEqual(geometry.bottomViewTopInset, 187)
    }

    func testAccessibilityTextSizesKeepDecorationOnRegularWidth() {
        let geometry = geometry(width: 820, height: 1180, dynamicTypeSize: .accessibility1)

        XCTAssertTrue(geometry.isIllustrationVisible)
    }

    func testIllustrationWidthIsCapped() {
        let geometry = geometry(width: 820, height: 1180)

        XCTAssertEqual(geometry.illustrationSize.width, 300)
    }

    func testShortIllustrationIsHidden() {
        // Height just enough for the illustration to fall under the 100pt floor
        let height: CGFloat = 250 // background = 142.5, illustration = 142.5 + 24 - 128 = 38.5
        let geometry = geometry(width: 390, height: height)

        XCTAssertFalse(geometry.isIllustrationVisible)
        XCTAssertEqual(geometry.bottomViewTopInset, 128)
    }
}
