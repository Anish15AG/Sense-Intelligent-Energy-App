//
//  AppliancesView.swift
//  Sense-IntelligentEnergy
//
//  View for the Appliances tab
//  Displays all connected appliances with controls
//

import SwiftUI

struct AppliancesView: View {
    @ObservedObject var viewModel: AppliancesViewModel
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.appliances) { appliance in
                    ApplianceRow(
                        appliance: appliance,
                        onToggle: {
                            viewModel.toggleAppliance(appliance)
                        }
                    )
                }
            }
            .navigationTitle("Appliances")
        }
    }
}

// Preview
struct AppliancesView_Previews: PreviewProvider {
    static var previews: some View {
        AppliancesView(viewModel: AppliancesViewModel())
    }
}
