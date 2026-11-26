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

@preconcurrency import DotLottie
import Foundation
import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

@MainActor
final class DotLottieSlideAnimationPlayer: ObservableObject {
    let animation: DotLottieAnimation

    private let loopSegment: (start: Float, end: Float)?
    private var themeId: String?
    private var isPlaying = false
    private var phase = LottiePlaybackPhase.intro
    private var eventObserver: DotLottieEventObserver?

    init(configuration: IKLottieConfiguration) {
        if let loopFrameStart = configuration.loopFrameStart, let loopFrameEnd = configuration.loopFrameEnd {
            loopSegment = (Float(loopFrameStart), Float(loopFrameEnd))
        } else {
            loopSegment = nil
        }
        themeId = configuration.themeId

        let options = DotLottiePlaybackOptions.intro(loopMode: configuration.loopMode, hasLoopSegment: loopSegment != nil)
        let animationConfig = AnimationConfig(
            autoplay: false,
            loop: options.isLooping,
            loopCount: options.loopCount,
            mode: options.mode,
            layout: Layout(fit: configuration.contentMode == .fit ? .contain : .cover)
        )
        animation = Self.makeAnimation(filename: configuration.filename, bundle: configuration.bundle, config: animationConfig)

        let eventObserver = DotLottieEventObserver { [weak self] in
            self?.animationDidLoad()
        } frameHandler: { [weak self] frame in
            self?.animationDidRenderFrame(frame)
        } completionHandler: { [weak self] in
            self?.animationDidComplete()
        }
        animation.subscribe(observer: eventObserver)
        self.eventObserver = eventObserver
    }

    func setPlaying(_ isPlaying: Bool) {
        self.isPlaying = isPlaying
        guard animation.isLoaded() else { return }

        if isPlaying {
            guard !animation.isPlaying() else { return }
            animation.play()
        } else {
            guard !animation.isPaused() else { return }
            animation.pause()
        }
    }

    func setTheme(_ themeId: String?) {
        self.themeId = themeId
        guard animation.isLoaded() else { return }

        if let themeId {
            animation.setTheme(themeId)
        } else {
            animation.resetTheme()
        }
    }

    private func animationDidLoad() {
        if let themeId {
            // The theme of `AnimationConfig` is ignored: it has to be set once the animation is loaded.
            animation.setTheme(themeId)
        }
        setPlaying(isPlaying)
    }

    /// DotLottie doesn't always emit `onComplete` at the end of a non looping playback, so also watch the frames.
    private func animationDidRenderFrame(_ frame: Float) {
        guard phase == .intro, loopSegment != nil, frame + 1 >= animation.totalFrames().rounded(.down) else { return }
        animationDidComplete()
    }

    private func animationDidComplete() {
        guard phase == .intro, let loopSegment else { return }
        phase = .loop

        let options = DotLottiePlaybackOptions.loopSegment
        animation.setSegments(segments: loopSegment)
        animation.setMode(mode: options.mode)
        animation.setLoopCount(options.loopCount)
        animation.setLoop(loop: options.isLooping)
        if isPlaying {
            animation.play(fromFrame: loopSegment.start)
        }
    }

    private static func makeAnimation(filename: String, bundle: Bundle, config: AnimationConfig) -> DotLottieAnimation {
        if let data = dotLottieData(named: filename, bundle: bundle) {
            return DotLottieAnimation(dotLottieData: data, config: config)
        }
        return DotLottieAnimation(fileName: filename, bundle: bundle, config: config)
    }

    /// Like Airbnb's Lottie, also look for the animation in the asset catalogs.
    private static func dotLottieData(named name: String, bundle: Bundle) -> Data? {
        if let url = bundle.url(forResource: name, withExtension: "lottie") {
            return try? Data(contentsOf: url)
        }
        return NSDataAsset(name: name, bundle: bundle)?.data
    }
}

/// DotLottie emits its events while ticking from the `MTKView` draw loop: observers are called on the main thread.
@MainActor
private final class DotLottieEventObserver: @preconcurrency Observer {
    private let loadHandler: () -> Void
    private let frameHandler: (Float) -> Void
    private let completionHandler: () -> Void

    init(
        loadHandler: @escaping () -> Void,
        frameHandler: @escaping (Float) -> Void,
        completionHandler: @escaping () -> Void
    ) {
        self.loadHandler = loadHandler
        self.frameHandler = frameHandler
        self.completionHandler = completionHandler
    }

    func onLoad() {
        loadHandler()
    }

    func onComplete() {
        completionHandler()
    }

    func onLoadError() {}
    func onPlay() {}
    func onPause() {}
    func onStop() {}
    func onFrame(frameNo: Float) {
        frameHandler(frameNo)
    }
    func onRender(frameNo: Float) {}
    func onLoop(loopCount: UInt32) {}
}
