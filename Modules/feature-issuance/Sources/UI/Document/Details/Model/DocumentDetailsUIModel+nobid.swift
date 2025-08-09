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
import logic_resources
import logic_ui
import nobid_core


public extension DocumentDetailsUIModel {
    var nobidMetadata: NobidDocumentMetadata {
        NobidDocumentMetadata(
            backgroundImageUrl: backgroundImageUrl,
            backgroundImage: nil,
            backgroundColor: backgroundColor,
            logoUrl: documentLogoUrl,
            textColor: textColor
        )
    }
}


public extension DocumentDetailsUIModel {
    var isPayment: Bool {
        //return docType == "A2PayIntesa" || docType == "urn:eu.europa.nobid:a2pay:1"
        //return type != .mDocPid && type != .sdJwtPid
        //return allValues.first { $0.label == "psp" } != nil
        return
            type == .other(formatType: "urn:eu.europa.nobid:a2pay:1")
            || type == .other(formatType: "A2PayIntesa")
    }
    
    var cardBackgroundImage: Image {
        return switch(type) {
        case .other(formatType: "urn:eu.europa.nobid:a2pay:1"):
            Theme.shared.image.nobidPaymentCardBgImage
        case .other(formatType: "A2PayIntesa"):
            Theme.shared.image.nobidCustomImage(name: "nobidPaymentBankomatCardBgImage")
        default:
            Theme.shared.image.nobidPidCardBgImage
        }
    }
  
    var cardTextColor: Color? {
        return switch(type) {
        case .other(formatType: "urn:eu.europa.nobid:a2pay:1"):
                .black
        case .other(formatType: "A2PayIntesa"):
            nil
        default:
            nil
        }
    }
  
  var customizedValues: [(label: String, value: String)] {
      allValues.sorted { $0.label < $1.label }
      // <C> this doesn't work; paymentValues is badly identified
      //isPayment ? paymentValues : allValues
  }
  
  var paymentValues: [(label: String, value: String)] {
//    return labelsWithMainTextForIds(ids: ["issuer", "sub", "currency"]).map { item in
    return labelsWithMainTextForIds(ids: ["Account number", "currency", "Expiration Time", "iat", "Issued by", "Scheme"]).map { item in
      (label: item.label, value: item.value)
    }
  }
      
  var allValues: [(label: String, value: String)] {
    return labelsWithMainText.map { item in
      (label: item.label, value: item.value)
    }
      
//    [
//      ("Issued by", "Intesa Sanpaolo"),
//      ("IBAN", "IT60 X054 2811 0100 0000 0123 456"),
//      ("Scheme", "BANCOMAT")
//    ]
  }
  
  func labelsWithMainTextForIds(ids: [String]) -> [(label: String, value: String, id: String)] {
    return labelsWithMainText.filter { item in
      ids.contains(item.label)
    }
  }
  
  var labelsWithMainText: [(label: String, value: String, id: String)] {
    func extractMainText(from items: [GenericExpandableItem]) -> [(label: String, value: String, id: String)] {
      var result: [(label: String, value: String, id: String)] = []
      
      for item in items {
        switch item {
        case .single(let data):
          let label = data.collapsed.overlineText?.toString ?? data.collapsed.mainText.toString
          let value = data.collapsed.mainText.toString
          let id = data.collapsed.id
          NobidLogger.debug("Single id=\(id); label=\(label); value=\(value)")
          result.append((label: label, value: value, id: id))
        case .nested(let data):
          // <C> uncomment this line to get the label/main text of the group item
          //result.append((label: data.collapsed.mainText.toString, value: data.collapsed.mainText.toString))
          result.append(contentsOf: extractMainText(from: data.expanded))
        }
      }
      return result
    }
    
    return extractMainText(from: documentFields)
  }

  //    let doc = self
  //    let isPayment = doc.docType == "A2PayIntesa" || doc.docType == "urn:eu.europa.nobid:a2pay:1"
  //    let line1 = isPayment ? doc.getStringValue("issuer") : doc.getFullName()
  //    let line2 = isPayment ? doc.getStringValue("sub") : doc.getStringValue("exp")
  //    let line3 = isPayment ? doc.getStringValue("currency") : doc.getStringValue("birth_date")
}
