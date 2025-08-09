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

public struct NobidNavigationBarView: View {
    public let leadingAction: (image: Image, action: () -> Void)?
    public let trailingActions: [(image: Image, action: () -> Void)]
    public let bgColor: Color // Color(red: 0.38, green: 0.27, blue: 0.62) // Purple background
    public let iconsColor: Color
    
  public init(
    leadingAction: (image: Image, action: () -> Void)?,
    trailingActions: [(image: Image, action: () -> Void)],
    bgColor: Color = .clear,
    iconsColor: Color = .black
  ) {
    self.leadingAction = leadingAction
    self.trailingActions = trailingActions
    self.bgColor = bgColor
    self.iconsColor = iconsColor
  }
  
    public var body: some View {
        ZStack {
            bgColor
                .ignoresSafeArea()
            
            HStack {
                if let leadingAction {
                    Button(action: leadingAction.action) {
                        leadingAction.image
                            .foregroundColor(iconsColor)
                            .padding(.leading, 16)
                    }
                }
                
                Spacer()
                
                ForEach(0..<trailingActions.count, id: \.self) { index in
                    Button(action: trailingActions[index].action) {
                        trailingActions[index].image
                            .foregroundColor(iconsColor)
                            .padding(.trailing, 16)
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .frame(height: 52)
    }
}

#Preview {
    NobidNavigationBarView(
        leadingAction: (Image(systemName: "chevron.left"), {}),
        trailingActions: [(Image(systemName: "trash"), {})]
    )
}
