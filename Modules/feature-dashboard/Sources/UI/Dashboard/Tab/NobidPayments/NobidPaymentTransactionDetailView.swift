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
import nobid_core
import logic_ui

struct NobidPaymentTransactionDetailView: View {
    @ObservedObject private var viewModel: NobidPaymentTransactionDetailViewModel

    init(
        transaction: NobidPaymentTransaction,
        onBackAction: @escaping () -> Void,
        paymentStatusService: PaymentStatusService
    ) {
        self.viewModel = NobidPaymentTransactionDetailViewModel(
            transaction: transaction,
            onBackAction: onBackAction,
            paymentStatusService: paymentStatusService
        )
    }

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                NobidNavigationBarView(
                    leadingAction: (Image(systemName: "arrow.left"), viewModel.onBackAction),
                    trailingActions: [
                        (Image(systemName: "questionmark"), {})
                    ]
                )
                .padding(.bottom, 2)

                // Amount
                Text("\(viewModel.transaction.amount) \(viewModel.transaction.currency)")
                    .font(.system(.title, design: .default, weight: .bold))
                    .foregroundColor(.primary)
                
                // Status
                Text(viewModel.transaction.status.rawValue.uppercased())
                    .font(.system(.caption, design: .default, weight: .medium))
                    .foregroundColor(viewModel.statusColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(viewModel.statusColor.opacity(0.2))
                    .clipShape(Capsule())
                
                // Merchant Section
                Text("Merchant")
                    .font(.system(.subheadline, design: .default))
                    .foregroundColor(.secondary)
                Text(viewModel.transaction.merchant)
                    .font(.system(.body, design: .default))
                    .foregroundColor(.primary)
                
                // Divider
                Divider()
                
                // Date Section
                Text("Date")
                    .font(.system(.subheadline, design: .default))
                    .foregroundColor(.secondary)
                Text(viewModel.formattedDate(viewModel.transaction.created))
                    .font(.system(.body, design: .default))
                    .foregroundColor(.primary)
                
                
                // Divider
                Divider()
                
                // Date Section
                Text("Payment Credential (Document) ID")
                    .font(.system(.subheadline, design: .default))
                    .foregroundColor(.secondary)
                Text(viewModel.transaction.docId)
                    .font(.system(.body, design: .default))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            .background(Color.white)
            .padding()
            .background(Color.white)
            .onAppear {
                Task {
                    await viewModel.fetchStatus()
                }
            }
        }
        .background(Color.white)
    }
}

