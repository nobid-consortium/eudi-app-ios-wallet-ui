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
import logic_core
import logic_business
import eudi_lib_sdjwt_swift
import EudiWalletKit
import feature_common


extension PresentationInteractorImpl {
    public func nobidReadAndSetPaymentInfoIntoCustomizationsAsync() async {
        do {
            let wallet: EudiWallet = self.walletKitController.wallet
            guard let docs = try await wallet.loadAllDocuments()
            else {
                NobidLogger.error("[paymentStatus] set psp & scheme: 1: FAILED: loadAllDocuments()")
                return
            }
            
            guard let docId = paymentContext.selectedMsctDocId
            else {
                NobidLogger.error("[paymentStatus] set psp & scheme: 1: FAILED: selectedMsctDocId NOT SET!")
                return
            }
            
            let paymentDoc = docs.first { $0.id == docId }
            
            guard let data = paymentDoc?.data, let string = String(data: data, encoding: .utf8)
            else {
                NobidLogger.error("[paymentStatus] set psp & scheme: 2: FAILED: read doc data: docId=\(docId)")
                return
            }
            
            let parser = CompactParser()
            guard let signedSdJwt = try? parser.getSignedSdJwt(serialisedString: string)
            else {
                NobidLogger.error("[paymentStatus] set psp & scheme: 3: FAILED: getSignedSdJwt")
                return
            }
            
            let claimSet = signedSdJwt.claimSet
            let claimsDict = try claimSet.toDictionary()
            //let disclosures = signedSdJwt.disclosures
            
            if let scheme = claimsDict["scheme"] as? String {
                paymentContext.selectedDocScheme = scheme
                NobidLogger.debug("[paymentStatus] set scheme: 4: scheme=\(paymentContext.selectedDocScheme ?? "NIL");")
            }
            else {
                NobidLogger.error("[paymentStatus] set psp & scheme: 5: FAILED: scheme NOT FOUND;")
            }
            
            if let psp = claimsDict["psp"] {
                paymentContext.selectedDocPspUrl = URL(string: "\(psp)")
                NobidLogger.debug("[paymentStatus] set psp: 6: psp=\(paymentContext.selectedDocPspUrl?.absoluteString ?? "NIL");")
            }
            else {
                NobidLogger.error("[paymentStatus] set psp & scheme: 7: FAILED: psp NOT FOUND;")
            }
        }
        catch {
            NobidLogger.error("[paymentStatus] set psp & scheme: 8: FAILED error=\(error)")
        }
    }
    
    
    public func nobidReadAndSetPaymentInfoIntoCustomizations(disclosedDocuments: [DocElements]) {
        if (paymentContext.isPaymentFlow == false) {
            return
        }
        
        if (paymentContext.selectedDocPaymentStatusUri != nil) {
            NobidLogger.debug("[paymentStatus] QUIT: set psp & scheme: paymentStatusUri already set! Likely this is MSCT flow which sets paymentStatusUri during msctUrl retrieval.")
            return
        }
        
        if (disclosedDocuments.filterPaymentDocuments().isEmpty) {
            NobidLogger.taskFailed("[consent][payment] payment flow IDENTIFIED but NONE payment credential identified! count=\(disclosedDocuments.count)")
            return
        }
        
        Task {
            await nobidReadAndSetPaymentInfoIntoCustomizationsAsync()
        }
    }
}
