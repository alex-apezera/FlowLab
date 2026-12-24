//
//  allowMeltControl.swift
//  FlowLab
//
//  Created by Алексей Езерский on 24.12.2026.
//

extension NavierStokesSolver {
    
    /// Контроль переключения режима запуска плавления
    func allowMeltControl(_ newValue: Bool) {
        let oldStep = params.startMeltingStep
        
        // ВКЛ/ВЫКЛ режима плавления
        if step >= oldStep && latentHeat < 1e6 {
            params.allowMelt = newValue
            params.startMeltingStep = newValue ? 0 : oldStep
        } else {
            params.allowMelt = false
        }
    }
}
