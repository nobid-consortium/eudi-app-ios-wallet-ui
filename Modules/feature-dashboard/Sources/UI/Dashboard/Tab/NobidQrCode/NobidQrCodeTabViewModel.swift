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
import logic_core
import logic_resources
import nobid_core
import logic_business
import feature_common

@Copyable
struct NobidQrCodeTabState: ViewState {

  //let config: ScannerUiConfig
  let error: LocalizableStringKey?
  let showInformativeText: Bool
  let informativeTest: LocalizableStringKey
  let allowScanning: Bool
  let failedScanAttempts: Int

  var title: LocalizableStringKey {
      return .scannerQrTitle
  }

  var caption: LocalizableStringKey {
      return .custom("")
  }
}

private extension NobidQrCodeTabState {
  static let MAX_ALLOWED_FAILED_SCANS = 5
}

final class NobidQrCodeTabViewModel<Router: RouterHost>: ViewModel<Router, NobidQrCodeTabState> {

  internal let interactor: ScannerInteractor
  private var dashboardViewModel: DashboardViewModel<Router>
  private let paymentContext: NobidPaymentContext

  init(
    //config: any UIConfigType,
    router: Router,
    interactor: ScannerInteractor,
    dashboardViewModel: DashboardViewModel<Router>,
    paymentContext: NobidPaymentContext

  ) {
//    guard let config = config as? ScannerUiConfig else {
//      fatalError("NobidQrCodeTabViewModel:: Invalid configuraton")
//    }
    self.interactor = interactor
    self.dashboardViewModel = dashboardViewModel
    self.paymentContext = paymentContext
    super.init(
      router: router,
      initialState: .init(
        //config: config,
        error: nil,
        showInformativeText: false,
        informativeTest: .qrScanInformativeText,
        allowScanning: true,
        failedScanAttempts: 0
      )
    )
  }

    func onBack() {
        self.dashboardViewModel.selectedTab = .documents
    }
    
  func onResult(scanResult: String) {
    NobidLogger.taskSucceed("SCANNED QRcode=\(scanResult);")
//      guard viewState.allowScanning else {
//          NobidLogger.error("onResult: QR code scanning is disabled")
//          return
//      }
//    setState { $0.copy(allowScanning: false) }
      
    Task {
      // <NOBID><C> some qrCodes are valid even if they are invalid, e.g. bankomat payments
      let isValid = true
            
      if isValid {
          NobidLogger.debug("scanned valid QRcode=\(scanResult);")
        await self.onScanResultValidated(scanResult: scanResult)
      }
//        else {
//
//        let updatedFailedAttempts = viewState.failedScanAttempts + 1
//        let maxFailedAttemptsExceeded = updatedFailedAttempts > NobidQrCodeTabState.MAX_ALLOWED_FAILED_SCANS
//
//        setState {
//          $0.copy(
//            showInformativeText: maxFailedAttemptsExceeded,
//            allowScanning: true,
//            failedScanAttempts: updatedFailedAttempts
//          )
//        }
//      }
    }
  }

  func onError() {
    setState {
      $0.copy(error: .cameraError)
    }
  }

  func onErrorClick() {
    UIApplication.shared.openAppSettings()
  }

  private func onScanResultValidated(scanResult: String) async {
      
      let issuingFlow = ScannerUiConfig.Flow.issuing(
        successNavigation: .push(.featureDashboardModule(.dashboard)),
        cancelNavigation: .pop
      )
      let flow = scanResult.hasPrefix("openid-credential-offer:") ? issuingFlow : ScannerUiConfig.Flow.presentation
      
    switch flow {
//    case .presentation:
//      router.push(
//        with: .featurePresentationModule(
//          .presentationRequest(
//            presentationCoordinator: await interactor.startCrossDevicePresentation(scanResult: scanResult),
//            originator: .featureDashboardModule(.dashboard)
//          )
//        )
//      )

    case .presentation:
        NobidLogger.taskSucceed("[QRscanner] case: PRESENTATION flow")
        paymentContext.resetVPresentationState()
        var shouldShowDocumentPicker = false
        let documents = self.msctDocuments
        if (NobidUtilities.isMsctQrCode(string: scanResult)) {
            if documents.count > 1 {
                // <C> skipping the document picker for now because it is not yet implemented with proper UI look
                //shouldShowDocumentPicker = true
                //NobidLogger.debug("[payment-MSCT] will show document picker: QR code is MSCT AND docCount=\(documents.count)")
                shouldShowDocumentPicker = false
                paymentContext.selectedMsctDocId = documents.first?.key
                NobidLogger.debug("[payment-MSCT] will NOT show document picker even for multiple MSCT documents: UI look is NOT ready yet! docCount=\(documents.count); selectedMsctDocId=\(paymentContext.selectedMsctDocId ?? "NIL")")
            }
            else if documents.count == 1 {
                paymentContext.selectedMsctDocId = documents.first?.key
                NobidLogger.debug("[payment-MSCT] will NOT show document picker: QR code is MSCT BUT docCount=\(documents.count); selectedMsctDocId=\(paymentContext.selectedMsctDocId ?? "NIL")")
            }
            else {
                NobidLogger.debug("[payment-MSCT] will NOT show document picker: QR code is MSCT BUT no documents are available; docCount=\(documents.count)")
            }
        }
        else {
            NobidLogger.debug("[payment-MSCT] will NOT show document picker: QR code is NOT MSCT: qrCode=\(scanResult)")
        }
        
        let documentPicker:FeaturePresentationRouteModule = .nobidDocumentPicker(
            presentationCoordinator: await interactor.startCrossDevicePresentation(scanResult: scanResult),
            originator: .featureDashboardModule(.dashboard),
            documents: documents
        )

        let presentationRequest:FeaturePresentationRouteModule = .presentationRequest(
            presentationCoordinator: await interactor.startCrossDevicePresentation(scanResult: scanResult),
            originator: .featureDashboardModule(.dashboard)
        )

          router.push(
            with: .featurePresentationModule(
                shouldShowDocumentPicker ? documentPicker : presentationRequest
            )
          )

//        router.push(
//            with: .featurePresentationModule(
//                .documentPicker(
//                    presentationCoordinator: await interactor.startCrossDevicePresentation(scanResult: scanResult),
//                    originator: .featureDashboardModule(.dashboard),
//                    documents: documents
//                )
//            )
//        )

// <FREDIEE>
//        let documentPicker:FeaturePresentationRouteModule = .documentPicker(
//            presentationCoordinator: await interactor.startCrossDevicePresentation(scanResult: scanResult),
//            originator: .featureDashboardModule(.dashboard)
//        )
//
//        let presentationRequest:FeaturePresentationRouteModule = .presentationRequest(
//            presentationCoordinator: await interactor.startCrossDevicePresentation(scanResult: scanResult),
//            originator: .featureDashboardModule(.dashboard)
//        )
//
//        let shouldDisplayDocumentPicker = true
//
//      router.push(
//        with: .featurePresentationModule(
//            shouldDisplayDocumentPicker ? documentPicker : presentationRequest
//        )
//      )
    case .issuing(let successNav, let cancelNav):
      NobidLogger.taskSucceed("[QRscanner] case: ISSUANCE flow")
      router.push(
        with: .featureIssuanceModule(
          .credentialOfferRequest(
            config: UIConfig.Generic(
              arguments: ["uri": scanResult],
              navigationSuccessType: successNav,
              navigationCancelType: cancelNav
            )
          )
        )
      )
    }
  }

  func pop() {
    router.pop()
  }
}
