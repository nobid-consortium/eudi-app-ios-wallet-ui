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
import nobid_core
import logic_resources
import feature_common

@Copyable
struct IssuanceOptionViewState: ViewState {
  let error: ContentErrorView.Config?
  let title: LocalizableStringKey
  let config: IssuanceFlowUiConfig
}

class IssuanceOptionViewModel<Router: RouterHost>: ViewModel<Router, IssuanceOptionViewState> {
  
  private let configurationContext: NobidConfigurationContext

  init(
    router: Router,
    config: any UIConfigType,
    configurationContext: NobidConfigurationContext
  ) {
      guard let config = config as? IssuanceFlowUiConfig else {
        fatalError("IssuanceOptionViewState:: Invalid configuraton")
      }
    self.configurationContext = configurationContext
    super.init(
      router: router,
      initialState: .init(
        error: nil,
        title: .addDocumentsToWallet,
        config: config
      )
    )
  }
  
  func onIssuerSelected(_ issuer: NobidIssuer) {
    configurationContext.issuer = issuer
  }

  func onScanClick() {
    // QR scan flow - not choose from list variant
    router.push(
      with: .featureCommonModule(
        .qrScanner(
          config: ScannerUiConfig(
            flow: .issuing(
              successNavigation: .popTo(
                .featureDashboardModule(
                  .dashboard
                )
              ),
              cancelNavigation: .popTo(
                .featureDashboardModule(
                    .issuanceOption(config: viewState.config)
                )
              )
            )
          )
        )
      )
    )
  }

  func onAddDocumentClick() {
    // Choose from list flow - is choose from list variant
    router.push(
      with: .featureIssuanceModule(
        .issuanceAddDocument(
          config: IssuanceFlowUiConfig(flow: .extraDocument, isChooseFromListVariant: true)
        )
      )
    )
  }

  func pop() {
    router.pop()
  }
}
