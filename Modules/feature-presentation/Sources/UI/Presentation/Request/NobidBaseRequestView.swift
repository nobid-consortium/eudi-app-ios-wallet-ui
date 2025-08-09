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
import nobid_core
import feature_common

public struct NobidBaseRequestView<Router: RouterHost>: View {

  @ObservedObject var viewModel: BaseRequestViewModel<Router>

  public init(
    with router: Router, 
    viewModel: BaseRequestViewModel<Router>
  ) {
    self.viewModel = viewModel
  }

  public var body: some View {
    ContentScreenView(
      padding: .zero,
      canScroll: true,
      errorConfig: viewModel.viewState.error,
      navigationTitle: .custom(""),//.dataSharingRequest,
      toolbarContent: nil//viewModel.toolbarContent()
    ) {
      content(
        viewState: viewModel.viewState,
        getScreenRect: getScreenRect(),
        onShare: viewModel.onShare,
        onBackAction: viewModel.onPop,
        onSelectionChanged: { id in
          Task {
            await viewModel.onSelectionChanged(id: id)
          }
        },
        isPaymentFlow: viewModel.isPaymentFlow,
        selectedDocIconUri: viewModel.selectedDocIconUri,
        transactionData: viewModel.transactionData
      )
    }
    .confirmationDialog(
      title: .requestDataInfoNotice,
      message: .requestDataSheetCaption,
      baseText: .okButton,
      isPresented: $viewModel.isRequestInfoModalShowing,
      baseAction: viewModel.onShowRequestInfoModal()
    )
    .confirmationDialog(
      title: viewModel.getTrustedRelyingParty(),
      message: viewModel.getTrustedRelyingPartyInfo(),
      baseText: .okButton,
      isPresented: $viewModel.isVerifiedEntityModalShowing,
      baseAction: viewModel.onVerifiedEntityModal()
    )
    .task {
      if !viewModel.viewState.initialized {
        await viewModel.doWork()
      }
    }
    .alertView(
      isPresented: $viewModel.itemsChanged,
      title: .custom(""),
      message: .incompleteRequestDataSelection
    )
  }
}

@MainActor
@ViewBuilder
private func content(
  viewState: RequestViewState,
  getScreenRect: CGRect,
  onShare: @escaping () -> Void,
  onBackAction: @escaping () -> Void,
  onSelectionChanged: @escaping @Sendable (String) -> Void,
  isPaymentFlow: Bool,
  selectedDocIconUri: URL?,
  transactionData: [String]?
) -> some View {
    // ContentHeaderConfig:
    //    public let icon: RemoteImageView.ImageContentOption
    //    public let mainTextConfig: TextConfig?
    //    public let relyingPartyData: RelyingPartyData?
    
    //let iconRemoteImage: RemoteImageView.ImageContentOption = viewState.contentHeaderConfig.icon
    //let iconRemoteImage: RemoteImageView.ImageContentOption? = viewState.contentHeaderConfig.relyingPartyData?.logo
    let verifier: String = viewState.contentHeaderConfig.relyingPartyData?.name?.toString ?? "Verifier"
    //let rpd = viewState.contentHeaderConfig.relyingPartyData
    let iconPlaceholder: Image = viewState.contentHeaderConfig.appIconAndTextData.appIcon
//    let iconUrl = iconRemoteImage?.url() ?? URL(string: "")
    
    let a2payObj = NobidUtilities.transactionDataFirstAsA2Pay(from: transactionData)
    let amount = String("\(a2payObj?.instructed_amount ?? "?") \(a2payObj?.currency ?? "?")")
    let merchant = a2payObj?.creditor_name ?? "unknown"
    let okButtonTitle = isPaymentFlow ? "Pay \(amount)" : "Share"

    NobidNavigationBarView(
      leadingAction: nil,
      trailingActions: [(Theme.shared.image.nobidCustomImage(name: "nobid-cross-black"), onBackAction)]
    )
    .padding(.bottom, 2)

    VStack(spacing: .zero) {
        if viewState.items.isEmpty {
        noDocumentsFound(getScreenRect: getScreenRect)
      }
        else {
          let titleText = isPaymentFlow ? "Allow payment request" : "Data sharing request"
          //let amount: String? = isPayment ? "55 EUR" : nil
          //let merchant = isPayment ? "Bar Bianco" : ""
          //let verifier = "Verifier"
          
          ScrollView {
              VStack(alignment: .leading, spacing: 16) {
                  HStack(spacing: 16) {
                      NobidRemoteImage(url: selectedDocIconUri, placeholderImage: iconPlaceholder, width: nil, height: 40)
                      Theme.shared.image.nobidCustomImage(name: "nobid-issue-toplogo")
                      Spacer()
                  }
                  .padding(.top, 26)
                  .padding(.bottom, 22)
                  
                  Text(titleText)
                      .font(.system(size: 32, weight: .medium))
                      .foregroundColor(.black)

                  if isPaymentFlow {
                      Text(amount)
                          .font(.system(size: 32, weight: .bold))
                          .foregroundColor(.black)

                      VStack(alignment: .leading, spacing: 7) {
                          
                          Text("Merchant")
                              .font(.system(size: 18, weight: .regular))
                              .foregroundColor(.gray)
                          
                          Text(merchant)
                              .font(.system(size: 22, weight: .bold))
                              .foregroundColor(.black)
                          
                          Divider()
                              .padding(.top, 8)
                      }
                  }

                  Text(
                      attributedDescription(
                          merchant: merchant,
                          verifier: verifier,
                          isPayment: isPaymentFlow
                      )
                  )
                      .font(.system(size: 16))
                      .foregroundColor(.black)

                  
                  HStack(spacing: 8) {
                      Theme.shared.image.nobidCustomImage(name: "nobid-shieldCheck")
                      Text("Mandatory data to be shared")
                          .font(.system(size: 16))
                          .foregroundColor(.black)
                  }
                  .padding(.top, 18)
                  .padding(.horizontal, 12)
                  
                  let first: RequestDataUiModel? = isPaymentFlow ? viewState.items.first : nil
                  let others: [RequestDataUiModel] = first != nil ? Array(viewState.items.dropFirst()) : viewState.items
                  
                  if let first {
                      let title = "Payment Method"
                      let values = first.toFlatArray()
                      NobidPaymentDetailsListView(isExpanded: true, title: title, items: values)
                  }
                  
                  if !others.isEmpty {
                      HStack(spacing: 8) {
                          Theme.shared.image.nobidCustomImage(name: "nobid-shieldCheck")
                          Text("Optional data to be shared")
                              .font(.system(size: 16))
                              .foregroundColor(.black)
                      }
                      .padding(.top, 18)
                      .padding(.horizontal, 12)

                      ForEach(others, id: \.id) { section in
                          WrapExpandableListView(
                            header: .init(
                                mainText: .custom(section.section.title),
                                supportingText: .viewDetails
                            ),
                            items: section.section.listItems,
                            hideSensitiveContent: false,
                            onItemClick: { onSelectionChanged($0.groupId) }
                          )
                      }
                  }

                  HStack(spacing: 8) {
                              Image(systemName: "exclamationmark.triangle.fill")
                                  .foregroundColor(Color.orange)
                                  .frame(width: 24, height: 24)
                              
                              Text("The incomplete submission of data may impact the service.")
                                  .font(.system(size: 16))
                                  .foregroundColor(.black)
                          }
                          .padding(.vertical, 8)
                          .padding(.horizontal, 12)
                          .background(Color(UIColor(red: 1.0, green: 0.98, blue: 0.94, alpha: 1.0)))
                          .cornerRadius(8)
                          .padding(.top, 16)

                  Text(attributedFooter())
                      .font(.system(size: 16))
                      .foregroundColor(.gray)
                      .padding(.vertical, 16)
                  
                  Spacer()
              }
              .padding(.horizontal, 20)
          }
          VStack (spacing: 24) {
              Button(action: onShare) {
                  HStack (spacing: 16) {
                              Text(okButtonTitle)
                                  .font(.system(size: 18, weight: .medium))
                                  .foregroundColor(.white)
                              
                      Theme.shared.image.nobidCustomImage(name: "nobid-shieldCheck-white")
                                  .resizable()
                                  .foregroundColor(.white)
                                  .frame(width: 32, height: 32)
                          }
                          .padding(.vertical, 16)
                          .padding(.horizontal, 16)
                          .frame(maxWidth: .infinity)
                          .background(Color.nobidButtonBackground)
                          .cornerRadius(8)
              }
                          
                          Button(action: onBackAction) {
                              Text("Cancel")
                                  .font(.system(size: 16))
                                  .foregroundColor(.gray)
                          }
                          .padding(.bottom, 46)
          }
          .padding(.horizontal, 20)
      }
    }
    .shimmer(isLoading: viewState.isLoading)
}

@MainActor
@ViewBuilder
private func noDocumentsFound(getScreenRect: CGRect) -> some View {
  VStack(alignment: .center) {

    Spacer()

    VStack(alignment: .center, spacing: SPACING_MEDIUM) {

      let imageSize = getScreenRect.width / 4

      Theme.shared.image.exclamationmarkCircle
        .renderingMode(.template)
        .resizable()
        .foregroundStyle(Theme.shared.color.secondaryFixed)
        .frame(width: imageSize, height: imageSize)

      Text(.requestDataNoDocument)
        .typography(Theme.shared.font.bodyLarge)
        .foregroundColor(Theme.shared.color.secondaryFixed)
        .multilineTextAlignment(.center)
    }

    Spacer()
  }
}

//#Preview {
//  let viewState = RequestViewState(
//    isLoading: false,
//    error: nil,
//    showMissingCredentials: false,
//    items: RequestDataUiModel.mockData(),
//    trustedRelyingPartyInfo: .requestDataVerifiedEntityMessage,
//    relyingParty: .custom("relying party"),
//    isTrusted: true,
//    allowShare: true,
//    originator: .featureDashboardModule(.dashboard),
//    initialized: true,
//    contentHeaderConfig: .init(
//      appIconAndTextData: AppIconAndTextData(
//        appIcon: ThemeManager.shared.image.logoEuDigitalIndentityWallet,
//        appText: ThemeManager.shared.image.euditext
//      )
//    )
//  )
//
//  ContentScreenView {
//    content(
//      viewState: viewState,
//      getScreenRect: UIScreen.main.bounds,
//      onShare: {},
//      onSelectionChanged: { _ in }
//    )
//  }
//}


private func attributedDescription(merchant: String, verifier: String, isPayment: Bool) -> AttributedString {
    let fullText = isPayment
        ? "Your data will be shared with the \(merchant) and \(verifier) to proceed with the payment process."
        : "This operation requires your permission and authentication. \(merchant) wants to enroll the following credential to your Wallet."
    var attributedString = AttributedString(fullText)
    
    if let merchantRange = attributedString.range(of: merchant) {
        attributedString[merchantRange].font = .systemFont(ofSize: 16, weight: .bold)
    }
    
    if isPayment, let verifierRange = attributedString.range(of: verifier) {
        attributedString[verifierRange].font = .systemFont(ofSize: 16, weight: .bold)
    }
    
    return attributedString
}

private func attributedFooter() -> AttributedString {
    let fullText = "For more information, read the Privacy Policy and the Terms and Conditions of Use"
    var attributedString = AttributedString(fullText)
    
    if let privacyRange = attributedString.range(of: "Privacy Policy") {
        attributedString[privacyRange].foregroundColor = .blue
    }
    
    if let termsRange = attributedString.range(of: "Terms and Conditions of Use") {
        attributedString[termsRange].foregroundColor = .blue
    }
    
    return attributedString
}


extension RemoteImageView.ImageContentOption {
    func url() -> URL? {
        switch self {
        case .none:
            return nil
        case .remoteImage(let url, _):
            return url
        case .image(_):
            return nil
        }
    }
}

public struct NobidRemoteImageContentOptionView: View {
    public let remoteImageContentOption: RemoteImageView.ImageContentOption
    public var body: some View {
        switch remoteImageContentOption {
        case .none: EmptyView()
        case .remoteImage(let url, let image):
            RemoteImageView(
                url: url,
                icon: image,
                width: getScreenRect().width / 2.5,
                height: nil
            )
            .frame(maxWidth: .infinity, alignment: .center)
        case .image(let image):
            image
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
        }
    }
}

