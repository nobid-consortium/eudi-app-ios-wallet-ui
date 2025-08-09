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
//import logic_ui
//import logic_core
//import logic_resources
//import nobid_core
//import logic_business
import feature_common


extension NobidQrCodeTabViewModel {
    var msctDocuments: [String: String] {  // [DocClaimsDecodable.id: DocClaimsDecodable.displayName] = [:]  // [DocClaimsDecodable.id: DocClaimsDecodable.displayName]] {
        guard let interactor: ScannerInteractorImpl = interactor as? ScannerInteractorImpl
        else {
            return [:]
        }
        let walletKitController: WalletKitController = interactor.walletKitController
        let docs: [DocClaimsDecodable] = walletKitController.fetchIssuedDocuments()
        return Dictionary(uniqueKeysWithValues: docs.filter{ Self.isMsctDocument(doc: $0)}.enumerated().map {
            return ($1.id, $1.displayName ?? $1.id)
        })
    }
    
    static func isMsctDocument(doc: DocClaimsDecodable) -> Bool {
        
        // * scheme=bancomat
        // * psp=https://apiuat.bancomat.it/eudiw
        // * docDataFormat=vc+sd-jwt
        
        //    NobidLogger.debug("[payment-MSCT] %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%")
        //    NobidLogger.debug("[payment-MSCT] doc.id=\(doc.id)")
        //    NobidLogger.debug("[payment-MSCT] doc.docType=\(doc.docType ?? "nil")")
        //    NobidLogger.debug("[payment-MSCT] doc.docDataFormat=\(doc.docDataFormat)")
        //    NobidLogger.debug("[payment-MSCT] doc.docClaims=\n\(doc.docClaims.map{ String("[payment-MSCT]  * \($0.name)=\($0.stringValue)") }.joined(separator: "\n"))")
        //    //        NobidLogger.debug("[payment-MSCT] ***************************************************")
        //    //        NobidLogger.debug("[payment-MSCT] doc=\($1)")
        //    NobidLogger.debug("[payment-MSCT] %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%")

        guard doc.docDataFormat == .sdjwt
        else {
            NobidLogger.debug("[payment-MSCT] doc (id=\(doc.id)) is NOT a MSCT document: because docDataFormat != .sdjwt")
            return false
        }
        
        guard let scheme = doc.docClaims.first(where: { $0.name == "scheme" })?.stringValue,
              scheme == "bancomat"
        else {
            NobidLogger.debug("[payment-MSCT] doc (id=\(doc.id)) is NOT a MSCT document: because scheme is not bancomat")
            return false
        }
        
        guard let psp = doc.docClaims.first(where: { $0.name == "psp" })?.stringValue,
              let _ = URL(string: psp)
        else {
            NobidLogger.debug("[payment-MSCT] doc (id=\(doc.id)) is NOT a MSCT document: because psp is not valid URL")
            return false
        }
        NobidLogger.debug("[payment-MSCT] doc (id=\(doc.id)) IS a MSCT document: name=\(doc.displayName ?? "nil")")
        return true
    }
}
