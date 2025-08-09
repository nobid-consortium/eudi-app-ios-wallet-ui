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
import Combine
import nobid_core
import SiopOpenID4VP

@MainActor
class NobidPaymentTransactionDetailViewModel: ObservableObject {
    @Published var transaction: NobidPaymentTransaction
    private let paymentStatusService: PaymentStatusService
    let onBackAction: () -> Void
    
    init(
        transaction: NobidPaymentTransaction,
        onBackAction: @escaping () -> Void,
        paymentStatusService: PaymentStatusService
    ) {
        self.transaction = transaction
        self.onBackAction = onBackAction
        self.paymentStatusService = paymentStatusService
    }
    
    func fetchStatus() async {
        guard let url = transaction.statusUpdateUrl else {
            NobidLogger.error("[paymentStatus] fetchStatus FAILED because transaction.statusUpdateUrl is NIL")
            return
        }
        NobidLogger.debug("[paymentStatus] fetchStatus ENTER: url=\(url)")
        let paymentStatus = await paymentStatusService.retrieveStatus(url: url)
        NobidLogger.debug("[paymentStatus] fetchStatus received status=\(paymentStatus)")
        transaction.status = NobidPaymentStatus(status: paymentStatus)
        NobidLogger.debug("[paymentStatus] fetchStatus new status=\(transaction.status)")
        NobidPaymentTransactionsManager.shared.updateStatus(id: transaction.id, status: transaction.status)
    }
    
    var statusColor: Color {
        switch transaction.status {
        case .pending: return .orange
        case .canceled: return .red
        case .completed: return .green
        }
    }
    
    // Format the date as "20 Jan 2025, 18:45"
    func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy, HH:mm"
        return formatter.string(from: date)
    }
}
