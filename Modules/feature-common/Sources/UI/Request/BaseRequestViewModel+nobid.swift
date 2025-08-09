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

// <NOBID> transaction_data support: showing transaction data in the consent screen
//
public extension BaseRequestViewModel {
    public func itemsWithTransactionData(items: [RequestDataUiModel]) -> [RequestDataUiModel] {
        NobidLogger.debug("[transaction_data] itemsWithTransactionData: 1: ENTER: items=\(items.count)")
        var retVal = items
        if let tdd = NobidUtilities.transactionDataAsRequestDataUI(from: paymentContext?.transactionData) {
            NobidLogger.debug("[transaction_data] itemsWithTransactionData: 2: tdd=\(tdd.count)")
            var items = [ExpandableListItem<DocumentElementClaim>]()
            for td in tdd {
                NobidLogger.debug("[transaction_data] itemsWithTransactionData: 3: td=\(td.title)")
                let item = ExpandableListItem<DocumentElementClaim>.single(
                    .init(
                        collapsed: .init(
                            mainText: .custom(td.value),
                            overlineText: .custom(td.title),
                            isBlur: false
                        ),
                        domainModel: nil
                    )
                )
                items.append(item)
            }
            let section = PresentationListItemSection(id: "tds", title: "Transaction Data", listItems: items )
            let requestDataUiModel = RequestDataUiModel(id: "tdm", section: section)
            retVal.append(requestDataUiModel)
        }
        NobidLogger.debug("[transaction_data] itemsWithTransactionData: 4: EXIT: items=\(items.count)")
        return retVal
    }
}
