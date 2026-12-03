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
import SwiftUI

struct DotLottieSlideAnimationView: View {
    @StateObject private var player: DotLottieSlideAnimationPlayer

    let configuration: IKLottieConfiguration
    let isPlaying: Bool

    init(configuration: IKLottieConfiguration, isPlaying: Bool) {
        self.configuration = configuration
        self.isPlaying = isPlaying
        _player = StateObject(wrappedValue: DotLottieSlideAnimationPlayer(configuration: configuration))
    }

    var body: some View {
        player.animation.view()
            .onAppear { player.setPlaying(isPlaying) }
            .onValueChange(of: isPlaying) { player.setPlaying($0) }
            .onValueChange(of: configuration.themeId) { player.setTheme($0) }
            .onDisappear { player.setPlaying(false) }
    }
}

private extension View {
    @ViewBuilder
    func onValueChange<Value: Equatable>(of value: Value, action: @escaping (Value) -> Void) -> some View {
        if #available(iOS 17.0, macOS 14.0, *) {
            onChange(of: value) { _, newValue in
                action(newValue)
            }
        } else {
            onChange(of: value) { newValue in
                action(newValue)
            }
        }
    }
}
