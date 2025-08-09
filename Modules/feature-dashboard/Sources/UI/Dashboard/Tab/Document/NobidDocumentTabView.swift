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
import logic_core
import nobid_core

struct NobidDocumentTabView<Router: RouterHost>: View {
    
    @Environment(\.scenePhase) private var scenePhase
    
    @ObservedObject private var viewModel: NobidDocumentTabViewModel<Router>
    
    @State var filteredCards: [NobidPlasticCardModel]
    
    @State private var selectedTab: String
    
    let tabs = ["All", "Personal", "Payment Methods"]
    
    public init(with viewModel: NobidDocumentTabViewModel<Router>) {
        self.viewModel = viewModel
        self.selectedTab = tabs[0]
        self.filteredCards = viewModel.viewState.cards
    }
    
    var navBar: some View {
        HStack {
            Text("Wallet")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.black)
            
            Spacer()

            Button(action: { viewModel.router.push(with: .featureDashboardModule(.sideMenu)) }) {
                Image(systemName: "gearshape")
                    .foregroundColor(.blue)
                    .frame(width: 24, height: 24)
            }
            
            Button(action: {}) {
                Image(systemName: "questionmark.circle")
                    .foregroundColor(.blue)
                    .frame(width: 24, height: 24)
            }
        }
        .padding(.horizontal, 16)
    }
    
    var buttonAddCard: some View {
        Button(action: { viewModel.onAdd() } ) {
            Text("Add a new credential")
                .font(.system(size: 16))
                .foregroundColor(.white)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: 60)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.nobidButtonBackground)
                )
        }
    }
    
    var buttonPay: some View {
        Button(action: { viewModel.onPay() } ) {
            Text("Pay")
                .font(.system(size: 16))
                .foregroundColor(.white)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: 60)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.red)
                )
        }
    }
    
    var filterView: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.self) { tab in
                Button(action: {
                    withAnimation { // Ensure filter change is animated
                        selectedTab = tab
                        let index = tabs.firstIndex(of: tab) ?? 0
                        switch index {
                        case 1:
                            filteredCards = viewModel.viewState.cards.filter { !$0.isPaymentCard }
                        case 2:
                            filteredCards = viewModel.viewState.cards.filter { $0.isPaymentCard }
                        default:
                            filteredCards = viewModel.viewState.cards
                        }
                    }
                }) {
                    Text(tab)
                        .font(.system(size: 16))
                        .foregroundColor(selectedTab == tab ? .black : .gray)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .background(
                            selectedTab == tab ?
                            RoundedRectangle(cornerRadius: 20).fill(Color(hex: 0xdedede)) :
                                RoundedRectangle(cornerRadius: 20).fill(Color.white)
                        )
                }
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    var body: some View {
        content(
            state: viewModel.viewState,
            onAction: { itemId in
                viewModel.onDocumentDetails(documentId: itemId)
            }
        )
        .background(Color.white)
        .onAppear {
          viewModel.onAppear()
          self.filteredCards = viewModel.viewState.cards
        }
    }
    
    @MainActor
    @ViewBuilder
    private func content(
        state: NobidDocumentTabState,
        onAction: @escaping (String) -> Void
    ) -> some View {
        VStack {
            navBar
                .padding(.top, 8)
            filterView
                .padding(.top, 3)
            NobidPlasticCardListView(
                cards: filteredCards,
                onCardDetail: { m in onAction(m.id) }
            )
            .padding(.top, 6)
            Spacer()
//            buttonPay
//                .padding(.top, 8)
            buttonAddCard
                .padding(.top, 8)
                .padding(.bottom, 12)
        }
        .padding(.horizontal, 20)
    }
}

@MainActor
@ViewBuilder
private func contentUnavailableView() -> some View {
  VStack(spacing: SPACING_SMALL) {
    Text(.noResults)
      .typography(Theme.shared.font.titleLarge)
      .fontWeight(.bold)

    Text(.noResultsDescription)
      .typography(Theme.shared.font.bodyLarge)
      .foregroundStyle(Theme.shared.color.onSurface)
      .multilineTextAlignment(.center)
  }
  .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
  .padding(.top, SPACING_LARGE_MEDIUM)
  .padding(.horizontal, SPACING_MEDIUM)
}


