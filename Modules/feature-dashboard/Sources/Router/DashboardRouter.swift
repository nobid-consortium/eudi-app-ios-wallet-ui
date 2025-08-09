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
import logic_ui
import logic_business
import logic_core
import SiopOpenID4VP
import nobid_core

@MainActor
public final class DashboardRouter {

  public static func resolve(module: FeatureDashboardRouteModule, host: some RouterHost) -> AnyView {
    switch module {
    case .dashboard:
      DashboardView(
        with: .init(
          router: host,
          dashboardInteractor: DIGraph.resolver.force(
            DashboardInteractor.self
          ),
          homeTabInteractor: DIGraph.resolver.force(
            HomeTabInteractor.self
          ),
          documentTabInteractor: DIGraph.resolver.force(
            DocumentTabInteractor.self
          ),
          transactionTabInteractor: DIGraph.resolver.force(
            TransactionTabInteractor.self
          ),
          deepLinkController: DIGraph.resolver.force(
            DeepLinkController.self
          ),
          paymentContext: NobidServiceRegistry.shared.paymentContext
        )
      ).eraseToAnyView()
    case .signDocument:
      SignDocumentView(
        with: .init(
          router: host,
          interactor: DIGraph.resolver.force(
            DocumentSignInteractor.self
          )
        )
      ).eraseToAnyView()
    case .nobidPaymentTransactionDetail(let paymentTransactionId):
        NobidPaymentTransactionDetailView(
            transaction: NobidPaymentTransactionsManager.shared.paymentTransactions
                .first {
                    $0.id == paymentTransactionId
                } ?? NobidPaymentTransaction.mocked(),
            onBackAction: { host.pop() },
            paymentStatusService: NobidServiceRegistry.shared.paymentStatusService
        )
      .eraseToAnyView()
        
    case .nobidPaymentTransactions(let documentId):
        NobidPaymentsTabView(
          with: .init(
            router: host,
            documentId: documentId
          ), 
          onBackAction: { host.pop() }
        )
      .eraseToAnyView()
        
    case .sideMenu:
      SideMenuView(
        with: .init(
          router: host,
          interactor: DIGraph.resolver.force(
            SideMenuInteractor.self
          ),
          walletKit: DIGraph.resolver.force(
            WalletKitController.self
          )
        )
      ).eraseToAnyView()
    case .issuanceOption(let config):
      NobidIssuanceOptionView(
        with: .init(
          router: host,
          config: config,
          configurationContext: NobidServiceRegistry.shared.configurationContext
        )
      ).eraseToAnyView()
    }
  }
}
