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
import Foundation
import logic_ui
import logic_core
import feature_common
import SiopOpenID4VP


@Copyable
struct NobidPaymentsTabState: ViewState {
  let isLoading: Bool
  let payments: [NobidPaymentTransaction]
}

final class NobidPaymentsTabViewModel<Router: RouterHost>: ViewModel<Router, NobidPaymentsTabState> {

  //private let interactor: NobidPaymentsTabInteractor

  init(
    router: Router,
    documentId: String? = nil
    //interactor: NobidPaymentsTabInteractor
  ) {
    //self.interactor = interactor
    super.init(
      router: router,
      initialState: .init(
        isLoading: false,
        payments: NobidPaymentTransactionsManager.shared
            .transactions(forDocument: documentId)
      )
    )
  }

  func onAppear() {
    fetch()
  }

  func fetch() {
    Task {
    }
  }

    func onNobidPaymentsDetails(transaction: NobidPaymentTransaction) {

        router.push(
          with: .featureDashboardModule(
            .nobidPaymentTransactionDetail(paymentTransactionId: transaction.id)
          )
        )
  }


  private func onMyWallet() {
    router.push(
      with: .featureDashboardModule(
        .sideMenu
      )
    )
  }

}
