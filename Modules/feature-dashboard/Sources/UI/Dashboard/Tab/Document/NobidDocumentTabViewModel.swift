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

extension DocClaimsDecodable {
    func getStringValue(_ claimName: String) -> String? {
        docClaims.first { $0.name == claimName }?.stringValue
    }
    
    func getFullName() -> String? {
        var retVal = ""
        if let given_name = getStringValue("given_name") {
            retVal = given_name
        }
        if let family_name = getStringValue("family_name") {
            if retVal.isEmpty == false {
                retVal += ""
            }
            retVal += family_name
        }
        return retVal.isEmpty ? nil : retVal
    }
    
    var debugDescription: String {
        return """
displayName=\(displayName ?? "NIL")
docType=\(docType ?? "NIL")
docDataFormat=\(docDataFormat)
documentTypeIdentifier=\(documentTypeIdentifier)
docClaims=\n\(docClaims.map{String("\($0.name)[\($0.displayName ?? "NIL")]=\($0.stringValue)")}.joined(separator: "\n"))
"""
    }
}

extension NobidPlasticCardModel {
    init(docClaimsDecodable doc: DocClaimsDecodable) {
        var backgroundImageUrl: URL? = doc.display?.first { $0.backgroundImageUrl != nil }?.backgroundImageUrl
        if backgroundImageUrl == nil {
            backgroundImageUrl = doc.issuerDisplay?.first { $0.backgroundImageUrl != nil }?.backgroundImageUrl
        }
        
        var documentLogoUrl: URL? = doc.display?.first { $0.logo?.uri != nil }?.logo?.uri
        if documentLogoUrl == nil {
            documentLogoUrl = doc.issuerDisplay?.first { $0.logo?.uri != nil }?.logo?.uri
        }
        
        var textColorString: String? = doc.display?.first { $0.textColor != nil }?.textColor
        if textColorString == nil {
            textColorString = doc.issuerDisplay?.first { $0.textColor != nil }?.textColor
        }
        var textColor: Color? = nil
        if let textColorString, textColorString.isEmpty == false {
            textColor = Color(hexString: textColorString)
        }
        
        var backgroundColorString: String? = doc.display?.first { $0.backgroundColor != nil }?.backgroundColor
        if backgroundColorString == nil {
            backgroundColorString = doc.issuerDisplay?.first { $0.backgroundColor != nil }?.backgroundColor
        }
        var backgroundColor: Color? = nil
        if let backgroundColorString, backgroundColorString.isEmpty == false {
            backgroundColor = Color(hexString: backgroundColorString)
        }
        
        if textColor == nil {
            textColor = NobidPlasticCardModel.textColor(docType: doc.docType ?? "")
        }
        
        let bgImage = NobidPlasticCardModel.cardBackgroundImage(docType: doc.docType ?? "")

        NobidLogger.debug("[meta] NobidPlasticCardModel(docClaimsDecodable:): backgroundImageUrl=\(backgroundImageUrl?.absoluteString ?? "nil")")
        NobidLogger.debug("[meta] NobidPlasticCardModel(docClaimsDecodable:): documentLogoUrl=\(documentLogoUrl?.absoluteString ?? "nil")")
        NobidLogger.debug("[meta] NobidPlasticCardModel(docClaimsDecodable:): backgroundColor=\(backgroundColorString ?? "nil")")
        NobidLogger.debug("[meta] NobidPlasticCardModel(docClaimsDecodable:): textColor=\(textColorString ?? "nil")")
        
        let isPayment = doc.docType == "A2PayIntesa" || doc.docType == "urn:eu.europa.nobid:a2pay:1"
        let fullName = doc.getFullName() ?? doc.displayName ?? ""
        let line1 = isPayment ? doc.getStringValue("issuer") : fullName
        let line2 = isPayment ? doc.getStringValue("sub") : doc.getStringValue("exp")
        let line3 = isPayment ? doc.getStringValue("currency") : doc.getStringValue("birth_date")
        
        self.init(docId: doc.id, isPaymentCard: isPayment,
                  line1: line1, line2: line2, line3: line3,
                  logoUrl: documentLogoUrl,
                  bgImage: bgImage,
                  bgImageUrl: backgroundImageUrl,
                  bgColor: backgroundColor,
                  textColor: textColor)
    }
}


@Copyable
struct NobidDocumentTabState: ViewState {
  let cards: [NobidPlasticCardModel]
}

final class NobidDocumentTabViewModel<Router: RouterHost>: ViewModel<Router, NobidDocumentTabState> {

  private let interactor: DocumentTabInteractor

  init(
    router: Router,
    interactor: DocumentTabInteractor
  ) {
    self.interactor = interactor

      super.init(
      router: router,
      initialState: .init(
        cards: []
      )
    )
  }

  func fetchDocuments() -> [NobidPlasticCardModel] {
    var cards: [NobidPlasticCardModel] = []
    if let interactor: DocumentTabInteractorImpl = interactor as? DocumentTabInteractorImpl
        {
        let walletKitController = interactor.walletKitController
        let docs: [DocClaimsDecodable] = walletKitController.fetchIssuedDocuments()
        cards = docs.compactMap {
            NobidLogger.debug("\n*****************************************************")
            NobidLogger.debug("\n\($0.debugDescription)")
            NobidLogger.debug("\n*****************************************************")
            return NobidPlasticCardModel(docClaimsDecodable: $0)
        }
    }
    return cards
  }
  
  func onAppear() {
    setState {
      $0.copy(
        cards: fetchDocuments()
      )
    }
  }
  
  func onDocumentDetails(documentId: String) {
    router.push(
      with: .featureIssuanceModule(
        .issuanceDocumentDetails(
          config: IssuanceDetailUiConfig(
            flow: .extraDocument(documentId)
          )
        )
      )
    )
  }

  func onAdd() {
    router.push(
      with: .featureDashboardModule(
        .issuanceOption(config: IssuanceFlowUiConfig(flow: .extraDocument))
      )
    )
  }

  func onPay() {
    router.push(
      with: .featureDashboardModule(
        .issuanceOption(config: IssuanceFlowUiConfig(flow: .extraDocument))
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
