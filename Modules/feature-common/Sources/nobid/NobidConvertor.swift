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
import nobid_core
import Foundation
import logic_ui

/*
 NobidDocumentSuccessView:
     public struct DocumentSuccessState<T: Sendable>: ViewState {
       let relyingParty: RelyingPartyData
       let items: [ListItemSection<T>]
     }

 public struct ListItemSection<T: Sendable>: Identifiable, Equatable, Routable {
   public let title: String
   public let listItems: [ExpandableListItem<T>]
 }
 
 public typealias GenericExpandableItem = ExpandableListItem<Sendable>

 public enum ExpandableListItem<T: Sendable>: Identifiable, Equatable, Sendable {
   case single(SingleListItemData)
   case nested(NestedListItemData)
 }

*/

public extension DocumentSuccessState {
    var isPayment: Bool {
        return items.first {
            $0.title.containsCaseInsensitive("bancomat")
            || $0.title.containsCaseInsensitive("sparkasse")
            || $0.title.containsCaseInsensitive("SEPA")
        } != nil
    }
    var detectDocTypeString: String {
        if (items.first{ $0.title.containsCaseInsensitive("bancomat") } != nil) {
            return "A2PayIntesa"
        }
        
        if (items.first{ $0.title.containsCaseInsensitive("sparkasse") } != nil) {
            return "urn:eu.europa.nobid:a2pay:1"
        }

        if (items.first{ $0.title.containsCaseInsensitive("sepa") } != nil) {
            return "urn:eu.europa.nobid:a2pay:1"
        }

        return "OTHER"
    }
}
    
public extension NobidPlasticCardModel {
    init(documentSuccessState: DocumentSuccessState<some Sendable>, documentMetadata: NobidDocumentMetadata?) {
        self.init(
            docId: "1",
            isPaymentCard: documentSuccessState.isPayment,
            line1: "",
            line2: documentSuccessState.items.first?.title ?? "",
            line3: "",
            logoUrl: documentMetadata?.logoUrl,
            bgImage: NobidPlasticCardModel.cardBackgroundImage(docType: documentSuccessState.detectDocTypeString),
            bgImageUrl: documentMetadata?.backgroundImageUrl,
            bgColor: documentMetadata?.backgroundColor,
            textColor: documentMetadata?.textColor ?? NobidPlasticCardModel.textColor(docType: documentSuccessState.detectDocTypeString)
        )
    }
}

public extension ListItemSection where T == Sendable {
    var listItemsAsTupple: [(label: String, value: String)] {
        let tripplet = NobidConvertor.extractMainText(from: listItems )
        return NobidConvertor.trippletAsTupple(from: tripplet)
    }
}

class NobidConvertor {

    static func trippletAsTupple(from items: [(label: String, value: String, id: String)]) -> [(label: String, value: String)] {
        return items.map { (label: $0.label, value: $0.value) }
    }
    
    static func extractMainText(from items: [GenericExpandableItem]) -> [(label: String, value: String, id: String)] {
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
}
