//
//  allowMeltControl.swift
//  FlowLab
//
//  Created by Алексей Езерский on 24.12.2026.
//

extension NavierStokesSolver {
    
    /// Контроль переключения режима запуска плавления
    func allowMeltControl() {
        let oldStep = params.startMeltingStep
        
        // ВКЛ/ВЫКЛ режима плавления
        if step >= oldStep && latentHeat < 1e6 {
            params.allowMelt = true
            params.startMeltingStep = 0
        } else {
            params.allowMelt = false
        }
    }
}
