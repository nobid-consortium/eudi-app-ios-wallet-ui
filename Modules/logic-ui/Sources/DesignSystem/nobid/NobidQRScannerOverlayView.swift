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
import logic_resources

public struct NobidQRScannerOverlayView: View {
    let onBackAction: () -> Void
    
    public init(onBackAction: @escaping () -> Void) {
        self.onBackAction = onBackAction
    }
    
    public var body: some View {
        ZStack {
            // Transparent background for the overlay
            //Color.black.opacity(0.4)
            //    .ignoresSafeArea()
            // Transparent shade on top so buttons are more visible
            VStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color.black.opacity(0.8), Color.clear]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 90) // Adjust height as needed
                .allowsHitTesting(false) // Make gradient non-clickable
                Spacer()
            }

            // Navigation bar and bottom labels
            VStack {
                HStack (spacing: 20) {
                    Button(action: onBackAction) {
                        ZStack {
                            Color.clear // Transparent layer to ensure tappable area
                            Theme.shared.image.nobidCustomImage(name: "nobid-cross")
                                .foregroundColor(.white)
                                .frame(width: 28, height: 28)
                                .offset(x:-20)  // compensate for the button's center (tappable area)
                        }
                        .frame(width: 120, height: 80) // Ensure the button tappable araea is large enough
                    }
                    
                    Spacer()
                    
                    Button(action: {}) {
                        Theme.shared.image.nobidCustomImage(name: "nobid-light")
                            .foregroundColor(.white)
                            .frame(width: 24, height: 24)
                    }
                    
                    Button(action: {}) {
                        Theme.shared.image.nobidCustomImage(name: "nobid-questionMark-white")
                            .foregroundColor(.white)
                            .frame(width: 24, height: 24)
                    }
                }
                .padding(.leading, 0)
                .padding(.trailing, 24)
                .padding(.top, 0)
                .padding(.bottom, 22)
                
                Spacer()
                
                VStack {
                    HStack {
                        Text("Scan")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.black)
                            .padding(.vertical, 10)
                            .padding(.horizontal, 16)
                            .background(Color.white)
                            .cornerRadius(20)
                        
                        Spacer()
                        
                        Text("Upload")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text("Enter")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 32)
                    .padding(.top, 22)
                    .padding(.bottom, 40)
                }
                    .background(Color.black)
                }
        }
    }
}

#Preview {
    NobidQRScannerOverlayView(onBackAction: {})
}
