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
import nobid_core

final class NobidDocumentPickerViewModel<Router: RouterHost>: BaseRequestViewModel<Router> {

  private let interactor: PresentationInteractor
  @Published var documents: [String: String]  // [DocClaimsDecodable.id: DocClaimsDecodable.displayName]

  init(
    router: Router,
    interactor: PresentationInteractor,
    originator: AppRoute,
    documents: [String: String],
    paymentContext: NobidPaymentContext
  ) {
    self.interactor = interactor
    self.documents = documents
    super.init(
      router: router, 
      originator: originator,
      paymentContext: paymentContext
    )
  }

    func onAppear() {
        if documents.isEmpty {
            navigateNext()
        }
    }
    
    func onSelectionChanged(id: String) {
        paymentContext?.selectedMsctDocId = id
        NobidLogger.debug("[payment-MSCT] DocPicker: Selected document id=\(id); name=\(documents[id] ?? "")")
        navigateNext()
    }
    
    func navigateNext() {
        if let route = self.getSuccessRoute() {
            self.router.push(with: route)
        }
    }
    
  override func getSuccessRoute() -> AppRoute? {
    return switch interactor.getCoordinator() {
    case .success(let remoteSessionCoordinator):
            .featurePresentationModule(
                .presentationRequest(
                    presentationCoordinator: remoteSessionCoordinator,
                    originator: getOriginator()
                )
            )
    case .failure: nil
    }
  }

  override func getPopRoute() -> AppRoute? {
    return getOriginator()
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
