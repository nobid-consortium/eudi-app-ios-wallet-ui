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
import nobid_core

@MainActor
public final class IssuanceRouter {

  public static func resolve(module: FeatureIssuanceRouteModule, host: some RouterHost) -> AnyView {
    switch module {
    case .issuanceAddDocument(config: let config):
        // Handle IPSZ configuration at Router level (only place allowed to access singletons)
        let configurationContext = NobidServiceRegistry.shared.configurationContext
        NobidLogger.debug("[IPSZ] IssuanceRouter: Before setting - configContext=\(ObjectIdentifier(configurationContext)); isIPSZIssuerUrl=\(configurationContext.isIPSZIssuerUrl); isIssuanceFlowChooseFromListVariant=\(configurationContext.isIssuanceFlowChooseFromListVariant); isIPSZflow=\(configurationContext.isIPSZflow)")
        configurationContext.isIssuanceFlowChooseFromListVariant = true
        NobidLogger.debug("[IPSZ] IssuanceRouter: After setting - configContext=\(ObjectIdentifier(configurationContext)); isIPSZIssuerUrl=\(configurationContext.isIPSZIssuerUrl); isIssuanceFlowChooseFromListVariant=\(configurationContext.isIssuanceFlowChooseFromListVariant); isIPSZflow=\(configurationContext.isIPSZflow)")
        
        // Ensure NobidServiceRegistry uses the same configured instance for library compatibility
        NobidServiceRegistry.shared.register(configurationContext: configurationContext)
        NobidLogger.debug("[IPSZ] IssuanceRouter: Registered configured context with NobidServiceRegistry")
        
        return AddDocumentView(
            with: .init(
                router: host,
                interactor: DIGraph.resolver.force(
                    AddDocumentInteractor.self
                ),
                deepLinkController: DIGraph.resolver.force(
                    DeepLinkController.self
                ),
                config: config
            )
        ).eraseToAnyView()
    case .issuanceDocumentDetails(config: let config):
      return NobidDocumentDetailsView(
        with: .init(
          router: host,
          interactor: DIGraph.resolver.force(
            DocumentDetailsInteractor.self
          ),
          config: config
        )
      ).eraseToAnyView()
    case .issuanceSuccess(
      let config,
      let uiModels,
      let documentMetadata
    ):
      let paymentStatusService = NobidServiceRegistry.shared.paymentStatusService
      return DocumentIssuanceSuccessView(
        with: .init(
          router: host,
          config: config,
          deepLinkController: DIGraph.resolver.force(
            DeepLinkController.self
          ),
          requestItems: uiModels.compactMap { $0 as? ListItemSection<Sendable> },
          documentMetadata: documentMetadata,
          paymentStatusService: paymentStatusService
        )
      ).eraseToAnyView()
    case .credentialOfferRequest(let config):
      return NobidDocumentOfferView(
        with: .init(
          router: host,
          interactor: DIGraph.resolver.force(
            DocumentOfferInteractor.self
          ),
          config: config
        )
      ).eraseToAnyView()
    case .issuanceCode(config: let config):
      //OfferCodeView(
      return NobidOfferCodeView(
        with: .init(
          router: host,
          interactor: DIGraph.resolver.force(
            DocumentOfferInteractor.self
          ),
          config: config
        )
      ).eraseToAnyView()
    }
  }
}
