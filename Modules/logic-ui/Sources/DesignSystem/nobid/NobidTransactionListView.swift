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
import SiopOpenID4VP
import logic_resources


public struct NobidTransactionListView: View {
    let transactions: [NobidPaymentTransaction]
    let seeAllAction: (() -> Void)?
    let onItemDetailAction: (NobidPaymentTransaction) -> Void

    public init(
        transactions: [NobidPaymentTransaction],
        seeAllAction: (() -> Void)?,
        onItemDetailAction: @escaping (NobidPaymentTransaction) -> Void
    ) {
        self.transactions = transactions
        self.seeAllAction = seeAllAction
        self.onItemDetailAction = onItemDetailAction
    }
    
    public var body: some View {
        if transactions.isEmpty {
            NobidTransactionListView_empty()
        } else {
            NobidTransactionListView_full(
                transactions: transactions,
                seeAllAction: seeAllAction,
                onItemDetailAction: onItemDetailAction
            )
        }
    }
}

public struct NobidTransactionListView_full: View {
    let transactions: [NobidPaymentTransaction]
    let seeAllAction: (() -> Void)?
    let onItemDetailAction: (NobidPaymentTransaction) -> Void

    public init(
        transactions: [NobidPaymentTransaction],
        seeAllAction: (() -> Void)?,
        onItemDetailAction: @escaping (NobidPaymentTransaction) -> Void
    ) {
        self.transactions = transactions
        self.seeAllAction = seeAllAction
        self.onItemDetailAction = onItemDetailAction
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                if let seeAllAction {
                    HStack {
                        Text("Latest transactions")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.black)
                        Spacer()
                        Button(action: seeAllAction) {
                            Text("See all")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.blue)
                        }
                    }
                }
                ForEach(transactions) { transaction in
                    HStack(spacing: 12) {
                        // Merchant logo or placeholder
                        if let url = transaction.merchantLogo {
                            AsyncImage(url: url) { image in
                                image
                                    .resizable()
                                    .scaledToFit()
                            } placeholder: {
                                Theme.shared.image.nobidCustomImage(name: "nobid-transactions-merchant-logo-placeholder")
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundColor(.gray)
                            }
                            .frame(width: 40, height: 40)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        } else {
                            Theme.shared.image.nobidCustomImage(name: "nobid-transactions-merchant-logo-placeholder")
                            //.renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(.gray)
                                .frame(width: 30, height: 30)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(transaction.merchant)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.black)
                            Text(formatDate(transaction.created))
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        Text("\(transaction.amount) \(transaction.currency)")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.black)
                    }
                    .onTapGesture {
                        onItemDetailAction(transaction)
                    }
                    .padding(.vertical, 8)
                }
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy, HH:mm"
        return formatter.string(from: date)
    }
}

public struct NobidTransactionListView_empty: View {
    public init() {}
    public var body: some View {
        VStack(spacing: 16) {
            Theme.shared.image.nobidCustomImage(name: "nobid-transactions-empty-logo")
                .resizable()
                .frame(width: 120, height: 120)
            
            Text("Your transactions will be listed here, go ahead and start using your EU Wallet!")
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .padding(.top, 32)
    }
}

#Preview {
    NobidTransactionListView(
        transactions: NobidPaymentTransaction.mockedList(),
        seeAllAction: {
        },
        onItemDetailAction: { _ in })
    Spacer()
}

