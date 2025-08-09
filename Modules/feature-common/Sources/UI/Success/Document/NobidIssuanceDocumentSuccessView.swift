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
import logic_business
import logic_ui


public struct NobidIssuanceDocumentSuccessView<Router: RouterHost, RequestItem: Sendable>: View {

  @ObservedObject private var viewModel: DocumentSuccessViewModel<Router, RequestItem>

  public init(
    with viewModel: DocumentSuccessViewModel<Router, RequestItem>
  ) {
    self.viewModel = viewModel
  }

    func onDone() {
        viewModel.router.push(with: .featureDashboardModule(.dashboard))
    }
    
  public var body: some View {
      content(
        viewState: viewModel.viewState,
        documentMetadata: viewModel.documentMetadata,
        onDone: onDone
      )
      .background(Color.white)
      .navigationBarHidden(true)
  }

@MainActor
@ViewBuilder
private func content(
  viewState: DocumentSuccessState<RequestItem>,
  documentMetadata: NobidDocumentMetadata?,
  onDone: @escaping () -> Void
) -> some View {
//      NobidNavigationBarView(
//        leadingAction: (Theme.shared.image.nobidCustomImage(name: "nobid-cross"), { viewModel.onDone() }),
//        trailingActions: [(Theme.shared.image.nobidCustomImage(name: "nobid-questionMark"), {})]
//      )
//      .padding(.bottom, 2)

    ScrollView (showsIndicators: false) {
        HStack {
            Text("You've just added:")
                .font(.system(size: 28, weight: .medium))
                .foregroundColor(.black)
            Spacer()
        }
        .padding(.top, 16)

        let cm = NobidPlasticCardModel(documentSuccessState: viewState, documentMetadata: documentMetadata)
        NobidPlasticCardView(
            model: cm
        )
        .padding(.top, 5)
        
        VStack(alignment: .leading, spacing: 16) {
            ForEach(viewState.items, id: \.id) { section in
                if let lis = section as? ListItemSection<Sendable> {
                    NobidDocItemListView(values: lis.listItemsAsTupple)
                }
            }
        }
        .padding(.top, 18)
        
        if let issuerLogoUrl = viewState.config.issuerLogoUrl {
            NobidRemoteImage(url: issuerLogoUrl, placeholderImage: Image(""), width: nil, height: 80)
                .padding(.top, 36)
                .padding(.bottom, 24)
        }

        Spacer()
        

  }
    .padding(.horizontal, 20)
    
    Button(action: onDone) {
        Text("Continue to wallet")
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.nobidButtonBackground)
            .cornerRadius(8)
    }
    .padding(.horizontal, 20)
    .padding(.vertical, 10)
}

@MainActor
@ViewBuilder
private func documents(
  viewState: DocumentSuccessState<RequestItem>,
  ignoreTrainingContent: Bool = true,
  backgroundColor: Color = Theme.shared.color.tertiary,
  onSelectionChanged: @escaping @Sendable (String) -> Void
) -> some View {
    VStack(alignment: .leading, spacing: SPACING_MEDIUM) {
        ForEach(viewState.items, id: \.id) { section in
            Text("doc: " + section.title)
            if let lis = section as? ListItemSection<Sendable> {
                NobidDocItemListView(values: lis.listItemsAsTupple)
            }
        }
    }
}

@MainActor
@ViewBuilder
private func documents_ORIG(
  viewState: DocumentSuccessState<RequestItem>,
  ignoreTrainingContent: Bool = true,
  backgroundColor: Color = Theme.shared.color.tertiary,
  onSelectionChanged: @escaping @Sendable (String) -> Void
) -> some View {
  if !viewState.items.isEmpty {
    VStack(alignment: .leading, spacing: SPACING_MEDIUM) {
      ForEach(viewState.items, id: \.id) { section in
        WrapExpandableListView(
          header: .init(
            mainText: .custom(section.title),
            supportingText: .viewDetails
          ),
          items: section.listItems,
          backgroundColor: backgroundColor,
          hideSensitiveContent: false,
          onItemClick: { onSelectionChanged($0.groupId) }
        )
        .shimmer(isLoading: viewState.isLoading)
      }
    }
  }
}

}
