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
import logic_ui
import logic_resources
import feature_common

struct NobidDocumentOfferView<Router: RouterHost>: View {

  @ObservedObject var viewModel: DocumentOfferViewModel<Router>

  init(with viewModel: DocumentOfferViewModel<Router>) {
    self.viewModel = viewModel
  }

  var body: some View {
    ContentScreenView(
      errorConfig: viewModel.viewState.error,
      navigationTitle: .custom(""),//.addDocumentRequest,
      toolbarContent: nil//viewModel.toolbarContent()
    ) {
      let viewState = viewModel.viewState
      content(
        isPayment: viewModel.isPayment,
        iconUrl: viewState.documentOfferUiModel.issuerLogo ?? URL(string: "https://example.com")!,
        issuerName: viewState.documentOfferUiModel.issuerName,
        offerNames: viewState.documentOfferUiModel.uiOffers.map { $0.listItem.mainText.toString },
        onOkAction: { viewModel.onIssueDocuments() },
        onBackAction: {
            viewModel.onPop()
        }
      )
    }
    .background(Color.white)
    .task {
      await viewModel.initialize()
    }
    .onReceive(NotificationCenter.default.publisher(for: NSNotification.CredentialOffer)) { data in
      guard let payload = data.userInfo else {
        return
      }
      viewModel.handleNotification(with: payload)
    }
  }
}

@MainActor
@ViewBuilder
private func content(
    isPayment: Bool,
    iconUrl: URL?,
    issuerName: String?,
    offerNames: [String],
    onOkAction: @escaping () -> Void,
    onBackAction: @escaping () -> Void
) -> some View
{
    NobidNavigationBarView(
        leadingAction: (Theme.shared.image.nobidCustomImage(name: "nobid-arrow-left"), onBackAction),
      trailingActions: [(Theme.shared.image.nobidCustomImage(name: "nobid-questionMark"), {})]
//      leadingAction: (Image(systemName: "arrow.left"), onBackAction),
//      trailingActions: [(Image(systemName: "magnifyingglass"), {})]
    )
    .padding(.bottom, 2)
    
    if offerNames.isEmpty {
        noDocumentsFound(imageSize: 80)
    }
    else {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 16) {
                    NobidRemoteImage(url: iconUrl, placeholderImage: Image(""), width: nil, height: 40)
                    Theme.shared.image.nobidCustomImage(name: "nobid-issue-toplogo")
                    Spacer()
                }
                .padding(.top, 42)
                .padding(.bottom, 26)
                
                Text(isPayment ? "Enrollment of a new payment method" : "Enrollment of your new credential")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(.black)
                
                Text(
                    attributedDescription(
                        issuerName: issuerName ?? "Issuer",
                        isPayment: isPayment
                    )
                )
                    .font(.system(size: 16))
                    .foregroundColor(.black)

                
                HStack(spacing: 8) {
                    Theme.shared.image.nobidCustomImage(name: "nobid-shieldCheck")
                    Text(isPayment ? "New payment method" : "New credential")
                        .font(.system(size: 16))
                        .foregroundColor(.black)
                }
                .padding(.top, 18)
                .padding(.horizontal, 12)
                
                ForEach(offerNames, id: \.self) { name in
                    
                    HStack(spacing: 8) {
                        Text(name)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.black)
                        Spacer()
                        Theme.shared.image.nobidCustomImage(name: "nobid-check")
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                }
                
                Text(attributedFooter())
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                    .padding(.vertical, 16)
                
                Spacer()
            }
            .padding(.horizontal, 20)
        }
        VStack (spacing: 24) {
            Button(action: onOkAction) {
                            Text("Next")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.nobidButtonBackground)
                                .cornerRadius(8)
                        }
                        
                        Button(action: onBackAction) {
                            Text("Cancel")
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                        }
        }
        .padding(.horizontal, 20)
    }
}

private func attributedDescription(issuerName: String, isPayment: Bool) -> AttributedString {
    let fullText = isPayment
        ? "This operation requires your permission and authentication. \(issuerName) wants to enroll the following payment method to your Wallet."
        : "This operation requires your permission and authentication. \(issuerName) wants to enroll the following credential to your Wallet."
        var attributedString = AttributedString(fullText)
        
        if let range = attributedString.range(of: issuerName) {
            attributedString[range].font = .systemFont(ofSize: 16, weight: .bold)
        }
        
        return attributedString
    }

private func attributedFooter() -> AttributedString {
    let fullText = "By pressing Next, you declare that you have read and understood the Privacy Policy and the Terms and Conditions of Use"
    var attributedString = AttributedString(fullText)
    
    if let privacyRange = attributedString.range(of: "Privacy Policy") {
        attributedString[privacyRange].foregroundColor = .blue
    }
    
    if let termsRange = attributedString.range(of: "Terms and Conditions of Use") {
        attributedString[termsRange].foregroundColor = .blue
    }
    
    return attributedString
}


@MainActor
@ViewBuilder
private func noDocumentsFound(imageSize: CGFloat) -> some View {
  VStack(alignment: .center) {

    Spacer()

      VStack(alignment: .center, spacing: 30) {

      Image(systemName: "exclamationmark.circle.fill")
        .renderingMode(.template)
        .resizable()
        .foregroundStyle(.black)
        .frame(width: imageSize, height: imageSize)

      Text("No document")
        .foregroundColor(.black)
        .multilineTextAlignment(.center)
    }

    Spacer()
  }
}



#Preview {
    content(
        isPayment: true,
        iconUrl: URL(string: "https://static.signicat.dev/mysignicat/2448dadb-1f08-4c7e-93ec-c63d1ce39c05/widget-logo?v=1")!,
        issuerName: "issuerName",
        offerNames: ["adsf", "asdf", "asdf", ],
        onOkAction: {},
        onBackAction: {}
    )
}

#Preview("No document") {
    content(
        isPayment: true,
        iconUrl: nil,
        issuerName: "issuerName",
        offerNames: [],
        onOkAction: {},
        onBackAction: {}
    )
}
