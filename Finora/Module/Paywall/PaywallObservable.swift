//
//  PaywallObservable.swift
//  Finora
//
//  Created by RaZza on 10/08/2026.
//

import Foundation

@Observable
class PaywallObservable {
    var plans: [PaywallPlan] = []
    var selectedPlan: PaywallPlan?
    
    init(plans: [PaywallPlan] = [.weekly, .monthly, .annual], selectedPlan: PaywallPlan? = nil) {
        self.plans = plans
        self.selectedPlan = selectedPlan
    }
    
    func onSelect(plan: PaywallPlan) {
        self.selectedPlan = plan
    }
    func isSelected(plan: PaywallPlan) -> Bool {
        return self.selectedPlan?.id == plan.id
    }
}
