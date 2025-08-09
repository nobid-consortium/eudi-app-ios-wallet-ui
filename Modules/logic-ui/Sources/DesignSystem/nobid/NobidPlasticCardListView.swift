/*
 * Copyright (c) 2023 European Commission
 *
 * Licensed under the EUPL, Version 1.2 or - as soon they will be approved by the European
 * Commission - subsequent versions of the EUPL (the "Licence"); You may not use this work
 * except in compliance with the Licence.
 *
 * You may obtain a copy of the Licence at:
 * https://joinup.ec.europa.eu/software/page/eupl
 *
 * Unless required by applicable law or agreed to in writing, software distributed under
 * the Licence is distributed on an "AS IS" basis, WITHOUT WARRANTIES OR CONDITIONS OF
 * ANY KIND, either express or implied. See the Licence for the specific language
 * governing permissions and limitations under the Licence.
 */
import SwiftUI

import SwiftUI

public struct NobidPlasticCardListView: View {
    public var cards: [NobidPlasticCardModel]
    public var onCardDetail: ((NobidPlasticCardModel) -> Void)?

    public init(cards: [NobidPlasticCardModel], onCardDetail: ( (NobidPlasticCardModel) -> Void)? = nil) {
        self.cards = cards
        self.onCardDetail = onCardDetail
    }
    
    public var body: some View {
        ZStack {
            Color.white
            List(cards) { card in
                NobidPlasticCardView(model: card)
                    .background(Color.white)
                    .padding(0)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
                    .scaleEffect(1.0)
                    .animation(
                        .spring(response: 0.5, dampingFraction: 0.7),
                        value: cards
                    )
                    .onTapGesture {
                        onCardDetail?(card)
                    }
                    .padding(.bottom, 14)
                    .background(Color.white)
            }
            .background(Color.white)
            .scrollIndicators(.hidden)
            .listStyle(.plain)
            
            // Transparent shade at the bottom
            VStack {
                Spacer()
                LinearGradient(
                    gradient: Gradient(colors: [Color.clear, Color.white.opacity(0.8)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 20) // Adjust height as needed
                .allowsHitTesting(false) // Make gradient non-clickable
            }
        }
    }
}
