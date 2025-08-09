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

public struct NobidProgressScreenView: View {
    public let message: String
    @State private var isAnimating = true
    
    public init(message: String = "Loading...") {
        self.message = message
    }
    
    public var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                Circle()
                    .trim(from: 0, to: 0.9)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [.nobidButtonBackground, .nobidButtonBackground.opacity(0.001)]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 6, lineCap: .round)
                    )
                    .frame(width: 60, height: 60)
                    .rotationEffect(Angle(degrees: isAnimating ? 360 : 0))
                    .animation(
                        Animation.linear(duration: 1)
                            .repeatForever(autoreverses: false),
                        value: isAnimating
                    )
                    .onAppear {
                        isAnimating = true
                    }
                
                Text(message)
                    .font(.system(size: 26).weight(.medium))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                
                Spacer()
            }
        }
    }
}

struct NobidProgressScreenView_Previews: PreviewProvider {
    static var previews: some View {
        NobidProgressScreenView(message: "Hold on, we're verifying your payment, asdf , adsf")
    }
}
