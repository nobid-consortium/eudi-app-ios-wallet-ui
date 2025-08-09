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
@_exported import logic_ui
@_exported import logic_resources
@_exported import logic_business
import nobid_core
import SiopOpenID4VP
import Combine

@Copyable
public struct DocumentSuccessState<T: Sendable>: ViewState {
  let config: DocumentSuccessUIConfig
  let relyingParty: RelyingPartyData
  let items: [ListItemSection<T>]
  let navigationTitle: LocalizableStringKey
  let isLoading: Bool
}

open class DocumentSuccessViewModel<Router: RouterHost, RequestItem: Sendable>: ViewModel<Router, DocumentSuccessState<RequestItem>> {

  private let deepLinkController: DeepLinkController
  public let paymentContext: NobidPaymentContext
  public let paymentStatusService: PaymentStatusService
  
  // Payment status tracking
  @Published public var paymentStatus: NobidPaymentStatus = .pending
  @Published public var isFetchingFinished = false

  public var documentMetadata: NobidDocumentMetadata?
    
  public init(
    router: Router,
    config: any UIConfigType,
    deepLinkController: DeepLinkController,
    requestItems: [any Routable],
    documentMetadata: NobidDocumentMetadata?,
    paymentContext: NobidPaymentContext,
    paymentStatusService: PaymentStatusService
  ) {
      self.documentMetadata = documentMetadata
      self.paymentContext = paymentContext
      self.paymentStatusService = paymentStatusService
      NobidLogger.debug("[paymentStatus] DocumentSuccessViewModel: isPaymentFlow=\(paymentContext.isPaymentFlow); paymentTransaction=\(paymentContext.paymentTransaction ?? "NIL")")

    guard let config = config as? DocumentSuccessUIConfig else {
      fatalError("BaseSuccessViewModel:: Invalid configuraton")
    }

    guard let requestItems = requestItems as? [ListItemSection<RequestItem>] else {
      fatalError("BaseSuccessViewModel:: ListItemSection")
    }

    self.deepLinkController = deepLinkController

    super.init(
      router: router,
      initialState: .init(
        config: config,
        relyingParty: RelyingPartyData(
          logo: config.issuerLogoUrl == nil ? nil : .remoteImage(config.issuerLogoUrl, nil),
          isVerified: config.relyingPartyIsTrusted,
          name: .custom(config.relyingParty ?? "")
        ),
        items: requestItems.removeTrailingContent(),
        // <NOBID> need to remove system navigation bar; Mainly needed for "You've just added" screen but hopefully it will not matter for others
        navigationTitle: .custom(""),
//        navigationTitle: config.relyingPartyIsTrusted
//        ? .documentAdded
//        : .dataShared,
        isLoading: false
      )
    )
  }

  open func doWork() async {
      await fetchPaymentStatusTask()
  }

  public func fetchPaymentStatusTask() async {
    NobidLogger.debug("[paymentStatus] fetchPaymentStatusTask START: paymentContext=\(paymentContext)")
    NobidLogger.debug("[paymentStatus] fetchPaymentStatusTask START: paymentContext.paymentTransaction=\(paymentContext.paymentTransaction)")
    for _ in 0...10 {
      paymentStatus = await fetchStatus()
      if paymentStatus != .pending {
        return
      }
      try? await Task.sleep(nanoseconds: 3_000_000_000)
    }
    isFetchingFinished = true
  }
  
  private func fetchStatus() async -> NobidPaymentStatus {
    guard
      var transaction = paymentContext.paymentTransaction as? NobidPaymentTransaction
    else {
      NobidLogger.error("[paymentStatus] fetchStatus FAILED because paymentContext.paymentTransaction is NIL")
      return .pending
    }
    guard
      let url = transaction.statusUpdateUrl
    else {
      NobidLogger.error("[paymentStatus] fetchStatus FAILED because transaction.statusUpdateUrl is NIL")
      return .pending
    }
    NobidLogger.debug("[paymentStatus] fetchStatus ENTER: url=\(url)")
    let paymentStatus = await paymentStatusService.retrieveStatus(url: url)
    NobidLogger.debug("[paymentStatus] fetchStatus received status=\(paymentStatus)")
    transaction.status = NobidPaymentStatus(status: paymentStatus)
    NobidLogger.debug("[paymentStatus] fetchStatus new status=\(transaction.status)")
    NobidPaymentTransactionsManager.shared.updateStatus(id: transaction.id, status: transaction.status)
    return transaction.status
  }

  open func onDone() {
    switch viewState.config.successNavigation {
    case .pop(let screen, let inclusive):
      router.popTo(with: screen, inclusive: inclusive)
        router.switchToHomeTab()
    case .deepLink(let url, let popToScreen):
      deepLinkController.cacheDeepLinkURL(url: url)
      router.popTo(with: popToScreen)
    case .push(let screen):
      router.push(with: screen)
    case .none:
      break
    }
  }

  func toolbarContent() -> ToolBarContent {
    .init(
      trailingActions: [
        Action(
          title: .doneButton
        ) {
          self.onDone()
        }
      ]
    )
  }
}
