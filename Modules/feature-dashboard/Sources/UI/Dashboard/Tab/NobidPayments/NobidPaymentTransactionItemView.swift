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

struct NobidPaymentTransactionItemView: View {
    let transaction: NobidPaymentTransaction
    
    var body: some View {
        HStack(spacing: 12) {
            // Merchant icon (placeholder for now)
            Image(systemName: "cart") // Replace with actual merchant logo if available
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .background(Color.gray.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            // Merchant and date
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.merchant)
                    .font(.system(.body, design: .default, weight: .bold))
                    .foregroundColor(.primary)
                
                Text(formattedDate(transaction.updated))
                    .font(.system(.subheadline, design: .default))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Amount and currency
            Text("\(transaction.amount) \(transaction.currency)")
                .font(.system(.title3, design: .default, weight: .bold))
                .foregroundColor(.primary)
        }
        .padding(.vertical, 8) // Matches the compact spacing in the design
    }
    
    // Format the date as "20 Jan 2025, 18:45"
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy, HH:mm"
        return formatter.string(from: date)
    }
}
