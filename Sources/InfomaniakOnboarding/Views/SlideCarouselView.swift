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

struct SlideCarouselView: View {
    @Binding var selectedSlide: Int

    let slides: [Slide]
    let isScrollEnabled: Bool

    private var clampedSelectedSlide: Binding<Int> {
        Binding(
            get: { min(max(selectedSlide, 0), max(slides.count - 1, 0)) },
            set: { selectedSlide = $0 }
        )
    }

    var body: some View {
        Group {
            #if os(macOS)
            SlidePagingMacOSView(
                selectedSlide: clampedSelectedSlide,
                slides: slides,
                isScrollEnabled: isScrollEnabled
            )
            #else
            if #available(iOS 17.0, *) {
                SlidePagingScrollView(selectedSlide: clampedSelectedSlide, slides: slides, isScrollEnabled: isScrollEnabled)
            } else {
                SlidePagingTabView(selectedSlide: clampedSelectedSlide, slides: slides, isScrollEnabled: isScrollEnabled)
            }
            #endif
        }
        // `clampedSelectedSlide` only clamps for display: the binding keeps the out-of-range
        // value when `slides` shrinks, so the selection and the page control would stay
        // out of range. Normalize it whenever the number of slides changes.
        .onValueChange(of: slides.count) { newCount in
            let clampedIndex = min(max(selectedSlide, 0), max(newCount - 1, 0))
            if clampedIndex != selectedSlide {
                selectedSlide = clampedIndex
            }
        }
    }
}

private struct SlidePagingMacOSView: View {
    @State private var dragOffset: CGFloat = 0

    @Binding var selectedSlide: Int

    let slides: [Slide]
    let isScrollEnabled: Bool

    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: 0) {
                ForEach(slides.indices, id: \.self) { index in
                    SlideView(slide: slides[index], isCurrent: index == selectedSlide)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                }
            }
            .offset(x: -CGFloat(selectedSlide) * proxy.size.width + dragOffset)
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onChanged { value in
                        guard isScrollEnabled else { return }
                        dragOffset = value.translation.width
                    }
                    .onEnded { value in
                        guard isScrollEnabled, !slides.isEmpty else {
                            dragOffset = 0
                            return
                        }

                        let proposedSlide = selectedSlide + (value.translation.width < 0 ? 1 : -1)
                        let shouldPage = abs(value.translation.width) >= proxy.size.width * 0.2
                        withAnimation {
                            if shouldPage {
                                selectedSlide = min(max(proposedSlide, 0), slides.count - 1)
                            }
                            dragOffset = 0
                        }
                    }
            )
        }
        .clipped()
        .ignoresSafeArea()
    }
}
