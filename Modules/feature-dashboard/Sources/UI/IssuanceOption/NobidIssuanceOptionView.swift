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
import logic_ui
import nobid_core

struct NobidIssuanceOptionView<Router: RouterHost>: View {
    @ObservedObject var viewModel: IssuanceOptionViewModel<Router>
    
    init(with viewModel: IssuanceOptionViewModel<Router>) {
        self.viewModel = viewModel
    }
    
    func onIssuerSelected(issuer: NobidIssuer) -> Void {
        viewModel.onIssuerSelected(issuer)
        viewModel.onAddDocumentClick()
    }
    
    var body: some View {
        NobidIssuanceOptionSubView(
            onIssuerSelected: onIssuerSelected,
            onQRCode: viewModel.onScanClick,
            onBack: viewModel.pop
        )
        .background(Color.white)
        .navigationBarHidden(true)
    }
}

struct NobidIssuanceOptionSubView: View {
    let onIssuerSelected: (NobidIssuer) -> Void
    let onQRCode: () -> Void
    let onBack: () -> Void
    
    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 14) {
                Button(action: onBack) {
                    Theme.shared.image.nobidCustomImage(name: "nobid-arrow-left")
                        .foregroundColor(.white)
                        .padding(.leading, 16)
                }
                Text("Add Document")
                    .font(.system(size: 34, weight: .bold))
                Spacer()
            }
            .padding(.top, 12)
            .padding(.bottom, 12)
            .padding(.leading, -10)
            ScrollView(.vertical, showsIndicators: false) {
                NobidIssuerOptionItemView(imageName: "nobid-issuer-logo-poste", imageHeight: 40, title: "Dati Identificativi della Persona", action: { onIssuerSelected(.nobidIssuerPosteItaliane) })
                NobidIssuerOptionItemView(imageName: "nobid-issuer-logo-ipsz", imageHeight: 45, title: "PID italiano", action: { onIssuerSelected(.nobidIssuerIpsz) })
            }
            NobidIssuerOptionItemView(imageName: "nobid-issuer-logo-qrcode", imageHeight: 65, title: "Scan QR code", action: { onQRCode() }, hideBackground: true)
        }
        .padding(.horizontal, 20)
    }
}

struct NobidIssuerOptionItemView: View {
    let imageName: String
    let imageHeight: CGFloat
    let title: String
    var titleYOffset: CGFloat = 0
    let action: () -> Void
    var hideBackground: Bool = false
    
    var body: some View {
        VStack {
            VStack (alignment: .center) {
                Theme.shared.image.nobidCustomImage(name: imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: imageHeight)
                    .padding(.top, 30)
            }
            .frame(height: 65)
//            .background(Color.red)
            
            VStack (alignment: .center) {
            Text(title)
                .multilineTextAlignment(.center)
                .font(.system(size: 18, weight: .regular))
                //.font(.subheadline).fontWeight(.medium)
                .foregroundColor(.black)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 65)
            .offset(y: titleYOffset)
//            .background(Color.red)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 130)
        .background(hideBackground ? Color.clear : Color.gray.opacity(0.06))
        .cornerRadius(10)
        .shadow(radius: 2)
        .padding(4)
        .onTapGesture {
            action()
        }
    }
}

#Preview {
    NobidIssuanceOptionSubView(
        onIssuerSelected: { _ in },
        onQRCode: {},
        onBack: {}
    )
}

