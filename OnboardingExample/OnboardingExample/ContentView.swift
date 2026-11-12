/*
 Infomaniak Onboarding - iOS
 Copyright (C) 2024 Infomaniak Network SA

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

import InfomaniakOnboarding
import SwiftUI

enum AnimationAccentColor: String, CaseIterable {
    case `default`
    case pink
}

extension Slide {
    static func exampleSlides(themeId: String, accentColor: Binding<AnimationAccentColor>) -> [Slide] {
        [
            Slide(
                backgroundImage: Image("onboarding-background-1"),
                content: .animation(IKLottieConfiguration(
                    id: 1,
                    filename: "illu_onboarding_1",
                    bundle: .main,
                    animationType: .dotLottie,
                    loopFrameStart: 54,
                    loopFrameEnd: 138,
                    themeId: themeId
                )),
                bottomView: VStack {
                    Text("Choisissez votre thème")
                    Picker("Thème", selection: accentColor) {
                        ForEach(AnimationAccentColor.allCases, id: \.self) { accentColor in
                            Text(accentColor.rawValue.capitalized)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding(.horizontal)
            ),
            Slide(
                backgroundImage: Image("onboarding-background-2"),
                content: .animation(IKLottieConfiguration(
                    id: 2,
                    filename: "illu_onboarding_2",
                    bundle: .main,
                    animationType: .dotLottie,
                    loopFrameStart: 108,
                    loopFrameEnd: 253,
                    themeId: themeId
                )),
                bottomView: VStack {
                    Text("Gagnez du temps avec les actions de balayage")
                    Text("Personnalisez librement vos raccourcis dans les paramètres de l'app.")
                }
                .padding(.horizontal)
            ),
            Slide(
                backgroundImage: Image("onboarding-background-3"),
                content: .animation(IKLottieConfiguration(
                    id: 3,
                    filename: "illu_onboarding_3",
                    bundle: .main,
                    animationType: .dotLottie,
                    loopFrameStart: 111,
                    loopFrameEnd: 187,
                    themeId: themeId
                )),
                bottomView: VStack {
                    Text("Appuyez quelques secondes sur un message pour en sélectionner plusieurs")
                    Text("Archivez, supprimez, déplacez ou mettez en favoris plusieurs messages en une fois.")
                }
                .padding(.horizontal)
            ),
            Slide(
                backgroundImage: Image("onboarding-background-4"),
                content: .animation(IKLottieConfiguration(
                    id: 4,
                    filename: "illu_onboarding_4",
                    bundle: .main,
                    animationType: .dotLottie,
                    loopFrameStart: 127,
                    loopFrameEnd: 236,
                    themeId: themeId
                )),
                bottomView: VStack {
                    Text("Lancez vous !")
                    Text("Créez une adresse gratuite ou connectez-vous à un compte Infomaniak existant.")
                }
                .padding(.horizontal)
            )
        ]
    }
}

struct ContentView: View {
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedSlide = 0
    @State private var accentColor = AnimationAccentColor.default

    private var themeId: String {
        "\(accentColor.rawValue)-\(colorScheme == .dark ? "dark" : "light")"
    }

    private var configuration: OnboardingConfiguration {
        OnboardingConfiguration(
            headerImage: Image("logo-text"),
            slides: Slide.exampleSlides(themeId: themeId, accentColor: $accentColor),
            isScrollEnabled: true,
            dismissHandler: {},
            isPageIndicatorHidden: false
        )
    }

    private var lastSlideIndex: Int {
        configuration.slides.count - 1
    }

    var body: some View {
        OnboardingCarouselView(
            configuration: configuration,
            selectedSlide: $selectedSlide,
            shouldAnimateBottomViewForIndex: { $0 == lastSlideIndex }
        ) { index in
            if index == lastSlideIndex {
                Button("Commencer") {}
                    .buttonStyle(.borderedProminent)
            } else {
                Button("Suivant") {
                    withAnimation { selectedSlide += 1 }
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}

#Preview {
    ContentView()
}
