//
//  initialize.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 21.02.2026.
//
//MARK: - Initial parameters State

extension NavierStokesSolver {
    
    /// Исходное состояние параметров решения
    func initialize () {
        dt = 0.001; step = 0; iterations = 0; t = 0;
        rx_avg = 1.0; rx_avg_old = 1.0; V_melt_avg = 0.0
        params.relaxationFactor = relaxationFactor
        params.maxIterations = maxIterations
        
        // Интегральные характеристики
        t_melt_phys = 0.0; delta_bar = 0
        q_sum = 0; q_bar_step = 0; q_double = 0; W_sum = 0
        Nu_sum = 0; Nu_int = 0; Nu_q = 0
        
        // Вычисление h - единого шага для квадратной сетки для EPM
        if useEnthalpyMethod { calculateGridStep() }
        
        // Начальная толщина расплава δ₀, W₀ [m] для ALE
        if !useEnthalpyMethod { params.initMeltWidth = Lx }
        
    }
    
}
