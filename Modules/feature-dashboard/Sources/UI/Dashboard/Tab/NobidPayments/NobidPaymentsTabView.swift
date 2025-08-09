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
import SiopOpenID4VP

struct NobidPaymentsTabView<Router: RouterHost>: View {

  @Environment(\.scenePhase) private var scenePhase

  @ObservedObject private var viewModel: NobidPaymentsTabViewModel<Router>
  @ObservedObject private var manager = NobidPaymentTransactionsManager.shared
  let onBackAction: (() -> Void)?

  public init(with viewModel: NobidPaymentsTabViewModel<Router>, onBackAction: (() -> Void)?) {
    self.viewModel = viewModel
    self.onBackAction = onBackAction
  }

  var body: some View {
    content(
        transactions: viewModel.viewState.payments,
        onItemDetailAction: {
            viewModel.onNobidPaymentsDetails(transaction: $0)
        },
        onBackAction: onBackAction
    )
    .background(Color.white)
    .onAppear {
      viewModel.onAppear()
    }
  }
}

@MainActor
@ViewBuilder
private func content(
    transactions: [NobidPaymentTransaction],
    onItemDetailAction: @escaping (NobidPaymentTransaction) -> Void,
    onBackAction: (() -> Void)?
) -> some View {
    VStack {
        if let onBackAction {
            NobidNavigationBarView(
                leadingAction: (Image(systemName: "arrow.left"), onBackAction),
                trailingActions: [
                    (Image(systemName: "magnifyingglass"), {}),
                    (Image(systemName: "slider.horizontal.3"), {})
                ]
            )
            .padding(.bottom, 2)
        }
        
        HStack {
            Text("Transactions")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.black)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        
        NobidTransactionListView(
            transactions:
                transactions,
                //NobidPaymentTransaction.mockedList(),
            seeAllAction: nil,
            onItemDetailAction: onItemDetailAction
        )
        .padding(.top, 20)
        
        Spacer()
    }
    .padding(.horizontal, 20)
}

//
//@MainActor
//@ViewBuilder
//private func content(
//    manager: NobidPaymentTransactionsManager,
//  onAction: @escaping (NobidPaymentTransaction) -> Void
//) -> some View {
//  VStack {
//    if manager.paymentTransactions.isEmpty {
//      contentUnavailableView()
//    } else if !manager.paymentTransactions.isEmpty {
//            List {
//                ForEach(manager.paymentTransactions) { item in
//                    NobidPaymentTransactionItemView(transaction: item)
//                        .onTapGesture {
//                            onAction(item)
//                        }
//                }
//                .listRowSeparator(.hidden)
//            }
//            .listRowInsets(.init(
//              top: SPACING_SMALL,
//              leading: SPACING_MEDIUM,
//              bottom: .zero,
//              trailing: SPACING_MEDIUM)
//            )
//      //.shimmer(isLoading: state.isLoading)
//      .listStyle(.plain)
//      .scrollIndicators(.hidden)
//      .clipped()
//    }
////      else if !state.isLoading {
////      contentUnavailableView()
////    }
//      else {
//      loader()
//    }
//  }
//  .background(Theme.shared.color.background)
//}
//
//@MainActor
//@ViewBuilder
//private func loader() -> some View {
//  Spacer()
//  ContentLoaderView(showLoader: .constant(true))
//  Spacer()
//}
//
//@MainActor
//@ViewBuilder
//private func contentUnavailableView() -> some View {
//  VStack(spacing: SPACING_SMALL) {
//    Text("No payments yet")
//      .typography(Theme.shared.font.titleLarge)
//      .fontWeight(.bold)
//
//    Text("Go and spend some money to see some payment transactions here ;-)")
//      .typography(Theme.shared.font.bodyLarge)
//      .foregroundStyle(Theme.shared.color.onSurface)
//      .multilineTextAlignment(.center)
//  }
//  .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
//  .padding(.top, SPACING_LARGE_MEDIUM)
//  .padding(.horizontal, SPACING_MEDIUM)
//}



#Preview {
  content(
    transactions: NobidPaymentTransactionsManager.shared.paymentTransactions,
    onItemDetailAction: { _ in },
    onBackAction: {}
  )
}
