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

import feature_common
import logic_core

final class PresentationRequestViewModel<Router: RouterHost>: BaseRequestViewModel<Router> {

  private let interactor: PresentationInteractor

  init(
    router: Router,
    interactor: PresentationInteractor,
    originator: AppRoute,
    paymentContext: NobidPaymentContext
  ) {
    self.interactor = interactor
    super.init(
      router: router, 
      originator: originator,
      paymentContext: paymentContext
    )
  }

  override func doWork() async {
    self.onStartLoading()

    NobidLogger.debug("[payment][transaction_data] doWork(): BEFORE: isPaymentFlow=\(self.paymentContext?.isPaymentFlow); transactionData.count=\(String(describing: self.paymentContext?.transactionData?.count))")
    // Process request synchronously to ensure transaction data is set before UI renders
    let result = await self.interactor.onDeviceEngagement()
    NobidLogger.debug("[payment][transaction_data] doWork(): AFTER: isPaymentFlow=\(self.paymentContext?.isPaymentFlow); transactionData.count=\(String(describing: self.paymentContext?.transactionData?.count))")

    switch result {
    case .success(let authenticationRequest):
      // Use the injected payment context instead of creating a temporary one
      // Ensure transactionData is set on the real payment context
      //paymentContext.transactionData = self.transactionData
      
      self.onReceivedItems(
        with: self.itemsWithTransactionData(
          items: authenticationRequest.requestDataCells
        ),
        title: .requestDataTitle(
          [authenticationRequest.relyingParty]
        ),
        relyingParty: .custom(authenticationRequest.relyingParty),
        isTrusted: authenticationRequest.isTrusted
      )
      setState {
        $0.copy(
          contentHeaderConfig: .init(
            appIconAndTextData: AppIconAndTextData(
              appIcon: ThemeManager.shared.image.logoEuDigitalIndentityWallet,
              appText: ThemeManager.shared.image.euditext
            ),
            description: .dataSharingTitle,
            mainText: getTitle(),
            relyingPartyData: RelyingPartyData(
              isVerified: viewState.isTrusted,
              name: getRelyingParty(),
              description: getCaption()
            )
          )
        )
      }
    case .failure:
      self.onEmptyDocuments()
    }
  }

  override func onShare() {
    Task {

      let items = self.viewState.items

      // Process response synchronously for consistency
      let result = await self.interactor.onResponsePrepare(requestItems: items)

      switch result {
      case .success:
        if let route = self.getSuccessRoute() {
          self.router.push(with: route)
        } else {
          self.router.popTo(
            with: self.getPopRoute() ?? .featureDashboardModule(.dashboard)
          )
        }
      case .failure(let error):
        self.onError(with: error)
      }
    }
  }

  override func getSuccessRoute() -> AppRoute? {
    return switch interactor.getCoordinator() {
    case .success(let remoteSessionCoordinator):
        .featureCommonModule(
          .biometry(
            config: UIConfig.Biometry(
              navigationTitle: .biometryConfirmRequest,
              caption: .requestDataShareBiometryCaption,
              quickPinOnlyCaption: .requestDataShareQuickPinCaption,
              navigationSuccessType: .push(
                .featurePresentationModule(
                  .presentationLoader(
                    relyingParty: getRelyingParty().toString,
                    relyingPartyisTrusted: getRelyingPartyIsTrusted(),
                    presentationCoordinator: remoteSessionCoordinator,
                    originator: getOriginator(),
                    items: viewState.items.filterSelectedRows()
                  )
                )
              ),
              navigationBackType: .pop,
              isPreAuthorization: false,
              shouldInitializeBiometricOnCreate: true
            )
          )
        )
    case .failure: nil
    }
  }

  override func getPopRoute() -> AppRoute? {
    return getOriginator()
  }

  override func getTitle() -> LocalizableStringKey {
    .dataSharingRequest
  }

  override func getCaption() -> LocalizableStringKey {
    .requestsTheFollowing
  }

  override func getDataRequestInfo() -> LocalizableStringKey {
    .requestDataInfoNotice
  }

  override func getRelyingParty() -> LocalizableStringKey {
    viewState.relyingParty
  }

  override func getRelyingPartyIsTrusted() -> Bool {
    viewState.isTrusted
  }

  override func getTitleCaption() -> LocalizableStringKey {
    .requestDataTitle([""])
  }

  override func getTrustedRelyingParty() -> LocalizableStringKey {
    .requestDataVerifiedEntity
  }

  override func getTrustedRelyingPartyInfo() -> LocalizableStringKey {
    .requestDataVerifiedEntityMessage
  }

  func handleDeepLinkNotification(with info: [AnyHashable: Any]) {
    guard let session = info["session"] as? RemoteSessionCoordinator else {
      return
    }
    resetState()
    interactor.updatePresentationCoordinator(with: session)
    Task { await doWork() }
  }
}
