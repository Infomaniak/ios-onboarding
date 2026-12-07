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

import DotLottie
import Lottie

struct DotLottiePlaybackOptions: Equatable {
    static var playOnce: DotLottiePlaybackOptions {
        DotLottiePlaybackOptions(isLooping: false, loopCount: 0, mode: .forward)
    }

    static var loopSegment: DotLottiePlaybackOptions {
        DotLottiePlaybackOptions(isLooping: true, loopCount: 0, mode: .forward)
    }

    let isLooping: Bool
    /// The number of plays while looping, 0 loops forever
    let loopCount: Int
    let mode: Mode

    /// The intro plays once when a loop segment follows it, otherwise it honours `loopMode`
    static func intro(loopMode: LottieLoopMode, hasLoopSegment: Bool) -> DotLottiePlaybackOptions {
        guard !hasLoopSegment else { return .playOnce }

        switch loopMode {
        case .playOnce:
            return .playOnce
        case .loop:
            return DotLottiePlaybackOptions(isLooping: true, loopCount: 0, mode: .forward)
        case .autoReverse:
            return DotLottiePlaybackOptions(isLooping: true, loopCount: 0, mode: .bounce)
        case .repeat(let count):
            return DotLottiePlaybackOptions(isLooping: true, loopCount: playCount(count), mode: .forward)
        case .repeatBackwards(let count):
            return DotLottiePlaybackOptions(isLooping: true, loopCount: playCount(count), mode: .bounce)
        @unknown default:
            return .playOnce
        }
    }

    private static func playCount(_ count: Float) -> Int {
        max(1, Int(count.rounded()))
    }
}
