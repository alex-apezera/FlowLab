//
//  solveStep.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 18.07.2025.
//
//MARK: - Solver Engine

import Foundation
extension NavierStokesSolver {
        
    /// РЕШЕНИЕ: попытка шага решения уравнений
    func solveStep() async -> Bool {
        
        // Управление вычислительным шагом
        var isStepStable = false
        var attempts = 0
        let fatalError = "❌ Fatal error: Failed to stabilize the solution."
        let maxAttempts = 6 /// Количество попыток уменьшения dt внутри одного шага
        
        // Статистические параметры
        var heatFluxW = 0.0, heatFluxE = 0.0, heatDiff = 0.0
        var currentMaxV = 0.0, currentCourant = 0.0
 
        // Запоминание текущего состояния расчетов
        if stateBuffer.isEmpty { stateBuffer.append(backupState()) }
        if stateBuffer.count > bufferLimit { stateBuffer.removeFirst() }

        // Шаг решения с текущим dt
        while !isStepStable && attempts < maxAttempts {
            do {
                try await solveΕquations()
                /// Выявление расходимости
                try detectDivergence(&isStepStable, &currentMaxV)
                /// Небольшая задержка для контроля асинхронности
                try await Task.sleep(nanoseconds: 500_000)
                
            } catch {
                /// Попытка восстановления состояния при расходимости
                await attemptRestoreState(&attempts)
            }
        }
        
        // Если шаг нестабилен - прекращаем расчет с уведомлением
        if !isStepStable { await updateStatus(fatalError)
            return false }
        
        // Ожидание завершения асинхронных операций
        await MainActor.run {
            
            // Адаптация релаксации для давления
            if useAdaptiveRelax { adaptiveFactor(maxPressureResidual) }
            
            // Попытка ускорения при наличии предыдущих откатов
            tryAcceleration()
            
            // Расчет характеристик плавления, тепловых потоков
            useEnthalpyMethod ?
            frontState(&heatFluxW, &heatFluxE, &heatDiff) :
            coldWallState(&heatFluxW, &heatFluxE, &heatDiff)
            
//            // Пересчёт адаптивного шага плавления (CFL-melt)
//            updateAdaptiveMeltDt()
            
            // Стабилизация и расчет адаптивного шага симуляции dt
            applyStability(currentMaxV, &currentCourant)
            
            // Сбор статистики
            addToStatistics(heatFluxW, heatFluxE, heatDiff, currentMaxV, currentCourant)
            
            // Обновление параметров на шаге моделирования
            updateStepParameters()
            
            // Контроль переключения режима запуска плавления
            allowMeltControl()

        }
        return true
    }
    
    /// Обновление параметров на шаге моделирования
    fileprivate func updateStepParameters() {
        // Переход к следующему шагу расчетов
        t += dt; params.timeStep = dt; state.t_melt_phys = time
        state.t = t; step += 1; state.step = step
    }

    /// ОШИБКА: расходимость
    enum SolverError: Error {
        case divergenceDetected    /// Обнаружена расходимость
        case pressureNotConverged  /// Метод давления не сошелся
        case temperatureOutOfBounds /// Т вышла за физические пределы
    }
    
    /// УСПЕШНЫЙ ШАГ: попытка ускорения
    fileprivate func tryAcceleration() {
        stableStepCount += 1
        if stableStepCount >= accelerationThreshold {
            /// Плавно наращиваем dt на 5%, если все стабильно
            dt = min(dt * 1.05, timeGap) ///timeGap — предел макс. шага
            stableStepCount = 0
        }
    }
    
    /// ОТКАТ: Если ошибка или расходимость
    fileprivate func attemptRestoreState(_ attempts: inout Int) async {
        attempts += 1
        if let safeState = stateBuffer.first {
            restoreState(from: safeState) /// восстановление состояния
            stateBuffer.removeAll() /// очистка буфера
        }
        dt /= 5.0 /// аварийное уменьшение шага по времени
        stableStepCount = 0 /// Сброс режима ускорения при ошибке
        // Уведомление о нестабильности состояния расчетов
        await updateStatus("⚠️ Rollback by \(bufferLimit) steps. Attempt \(attempts). dt = \(String(format: "%.2e",dt))")
    }
    
    ///  КОНТРОЛЬ: Проверка расходимости
    fileprivate func detectDivergence(_ isStepStable: inout Bool, _ currentMaxV: inout Double) throws {
        /// При заморозке скоростей - обнуляем V max и продолжаем расчет
        if isFrozen {currentMaxV = 0.0; isStepStable = true; return}
        
        /// Проверка на расходимость  (аномальный рост V, Ra, t)
        currentMaxV = maxVelocityValue
        if currentMaxV.isNaN  || currentMaxV > 1e5 || Ra.isNaN || t > 1e8 {
            throw SolverError.divergenceDetected
        }
        
        isStepStable = true /// Если дошли сюда — шаг успешен
    }
    
}
