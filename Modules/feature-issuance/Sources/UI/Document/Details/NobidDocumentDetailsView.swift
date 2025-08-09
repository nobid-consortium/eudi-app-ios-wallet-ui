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
import feature_common
import logic_resources
import SiopOpenID4VP

extension NobidPlasticCardModel {
    init(documentDetailsUIModel doc: DocumentDetailsUIModel, isPayment: Bool) {
        let line1 = ""
        let line2 = doc.documentName
        let line3 = ""
        
        self.init(
            docId: doc.id,
            isPaymentCard: isPayment,
            line1: line1, line2: line2, line3: line3,
            logoUrl: doc.documentLogoUrl,
            bgImage: doc.cardBackgroundImage,
            bgImageUrl: doc.backgroundImageUrl,
            bgColor: doc.backgroundColor,
            textColor: doc.textColor ?? doc.cardTextColor // fallback to hardcoded
        )
    }
}



struct NobidDocumentDetailsView<Router: RouterHost>: View {

  @ObservedObject var viewModel: NobidDocumentDetailsViewModel<Router>

  init(with viewModel: NobidDocumentDetailsViewModel<Router>) {
    self.viewModel = viewModel
  }

  var body: some View {
    ContentScreenView(
      padding: .zero,
      canScroll: !viewModel.viewState.hasContinueButton,
      errorConfig: viewModel.viewState.error,
      navigationTitle: nil,
      toolbarContent: nil
    ) {

      content(
        document: viewModel.viewState.document,
        onBackAction: { viewModel.router.pop() },
        onDeleteAction: { viewModel.onShowDeleteModal() },
        onItemDetailAction: viewModel.onItemDetailAction,
//            { transaction in
//            viewModel.onItemDetailAction(transaction: transaction)
//        },
        onSeeAllTransactions: { viewModel.onSeeAllTransactions() },
        values: viewModel.viewState.document.customizedValues
      )
//      content(
//        viewState: viewModel.viewState,
//        isVisible: viewModel.isVisible
//      ) {
//        viewModel.showAlert = true
//      } onContinue: {
//        viewModel.onContinue()
//      } onShowDeleteModal: {
//        viewModel.onShowDeleteModal()
//      }
    }
    .confirmationDialog(
      title: .custom(""),
      message: .deleteDocumentConfirmDialog,
      destructiveText: .deleteDocument,
      baseText: .cancelButton,
      isPresented: $viewModel.isDeletionModalShowing,
      destructiveAction: {
        viewModel.onDeleteDocument()
      },
      baseAction: viewModel.onShowDeleteModal()
    )
    .alertView(
      isPresented: $viewModel.showAlert,
      title: viewModel.alertTitle(),
      message: viewModel.alertMessage(),
      buttonText: .close,
      onDismiss: {
        viewModel.showAlert = false
      }
    )
    .task {
      await viewModel.fetchDocumentDetails()
      await viewModel.bookmarked()
    }
  }
}

@MainActor
@ViewBuilder
private func content(
  document: DocumentDetailsUIModel,
  onBackAction: (() -> Void)?,
  onDeleteAction: (() -> Void)?,
  onItemDetailAction: @escaping (NobidPaymentTransaction) -> Void,
  onSeeAllTransactions: @escaping (() -> Void),
  values: [(label: String, value: String)]
) -> some View {
  NobidNavigationBarView(
    leadingAction: (Theme.shared.image.nobidCustomImage(name: "nobid-arrow-left"), onBackAction ?? {}),
//    trailingActions: [(Theme.shared.image.nobidCustomImage(name: "nobid-trash"), onDeleteAction ?? {})]
//    leadingAction: (Image(systemName: "arrow.left"), onBackAction ?? {}),
    trailingActions: [(Image(systemName: "trash"), onDeleteAction ?? {})]
  )
  .padding(.bottom, 2)
  
  ScrollView(showsIndicators: false) {
//    document.cardBackgroundImage
//      .resizable()
//      .aspectRatio(5/3, contentMode: .fit)
      
      let cm = NobidPlasticCardModel(documentDetailsUIModel: document, isPayment: document.isPayment)
      NobidPlasticCardView(
          model: cm
      )
      //.padding(.top, 5)

    
    if document.isPayment {
        NobidTransactionListView(
            transactions:
                Array(NobidPaymentTransactionsManager.shared.transactions(forDocument: document.id).prefix(3)),
                //NobidPaymentTransaction.mockedList(),
            seeAllAction: onSeeAllTransactions,
            onItemDetailAction: onItemDetailAction
        )
        .padding(.top, 20)
    }

    HStack {
      Text(document.isPayment ? "Bank account details" : "Document details")
          .font(.system(size: 16, weight: .bold))
          .foregroundColor(.black)
      Spacer()
    }
    .padding(.top, 32)

    HStack {
      NobidDocItemListView(values: values)
      Spacer()
    }
    .padding(.top, 10)

      if let issuer = document.issuer {
          NobidRemoteImage(url: issuer.logoUrl, placeholderImage: Image(""), width: nil, height: 80)
              .padding(.top, 36)
              .padding(.bottom, 24)
      }

    HStack(spacing: 8) {
      Image(systemName: "message")
        .foregroundColor(.blue)
      Text("Something is not working?")
        .font(.system(size: 14, weight: .medium))
        .foregroundColor(.blue)
    }
    .padding(.top, 20)
    
    Color.clear.frame(height: 64)
  }
  .padding(.horizontal, 24)
}


@MainActor
@ViewBuilder
private func content_ORIG(
  viewState: NobidDocumentDetailsViewState,
  isVisible: Bool,
  showAlert: @escaping () -> Void,
  onContinue: @escaping () -> Void,
  onShowDeleteModal: @escaping () -> Void
) -> some View {
  ScrollView {
    VStack(alignment: .leading, spacing: SPACING_MEDIUM) {
      Text(viewState.document.documentName)
        .font(.largeTitle)
        .bold()
        .frame(maxWidth: .infinity, alignment: .leading)

      VStack(spacing: .zero) {
        WrapExpandableListView(
          items: viewState.document.documentFields,
          hideSensitiveContent: isVisible)
      }
      .shimmer(isLoading: viewState.isLoading)

      if let issuer = viewState.document.issuer {
        VStack(spacing: SPACING_SMALL) {
          Text(.genericIssuer)
            .typography(Theme.shared.font.bodySmall)
            .fontWeight(.semibold)
            .foregroundStyle(Theme.shared.color.onSurfaceVariant)
            .frame(maxWidth: .infinity, alignment: .leading)

          CardViewWithLogoView(
            icon: .remoteImage(issuer.logoUrl, nil),
            title: .custom(issuer.name)
          )
        }
        .shimmer(isLoading: viewState.isLoading)
      }

      if viewState.hasDeleteAction {
        WrapButtonView(
          style: .error,
          title: .deleteDocument,
          isLoading: viewState.isLoading,
          onAction: onShowDeleteModal()
        )
      }

      if viewState.hasContinueButton {
        WrapButtonView(
          style: .primary,
          title: .issuanceDetailsContinueButton,
          isLoading: viewState.isLoading,
          onAction: onContinue()
        )
      }
    }
    .padding(Theme.shared.dimension.padding)
  }
}

//#Preview {
//  let viewState = NobidDocumentDetailsViewState(
//    document: DocumentDetailsUIModel.mock(),
//    isLoading: false,
//    error: nil,
//    config: IssuanceDetailUiConfig(
//      flow: .extraDocument("documentId")
//    ),
//    hasDeleteAction: true,
//    documentFieldsCount: DocumentDetailsUIModel.mock().documentFields.count,
//    isBookmarked: true
//  )
//
//  ContentScreenView(
//    padding: .zero,
//    canScroll: true
//  ) {
//    content(
//      viewState: viewState,
//      isVisible: true,
//      showAlert: {},
//      onContinue: {},
//      onShowDeleteModal: {}
//    )
//  }
//}
