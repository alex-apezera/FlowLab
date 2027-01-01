//
//  SimulationParameters.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 13.11.2025.
//

// MARK: - Simulation Parameters Data model.

/// Параметры, необходимые для решения задачи
struct SimulationParameters: Codable, Sendable {
    
    //Геометрия области моделирования (тестовые значения)
    
    /// Число узлов по ширине (>1)
    var nx: Int = 100
    /// Число узлов по высоте (>1)
    var ny: Int = 100
    
    /// Ширина [m] (>0)
    ///
    /// Для метода ALE  принимается равной начальной щирине расплава
    var Lx: Double = 0.06
    /// Высота [m] (>0)
    var Ly: Double = 0.06
    /// Коэфф-ты  растяжения сетки от центра к границам для метода ALE (≥0)
    var stretch_x: Double = 0.0
    var stretch_y: Double = 0.0
    
    /// Ограничение по ширине расплава для метода ALE ( > 1 )
    ///
    ///  Для теста  ALE  берется равным Lx / W₀,
    ///  чтобы конечная ширина расплава  совпадала с шириной области.
    var Rx: Double = 1.0
    
    // Гравитация
    /// cкорость вращения вектора [º/h]
    var gravityRotationVelocity: Double = 0.0
    /// начальный угол вектора  0 = 0º ( ↓ ), 90 = 90º ( ← )
    var gravityInitialAngle: Double = 0.0
    /// синхронизация угла вектора с тепловыми картами полей
    var isGravitySynchronized: Bool = false
    /// ускорение свободного падения [m/s²]
    var gMagnitude = 9.81
    
    // Подвод тепла к левой горячей стенке
    var heatingType: HeatingType = .temperature /// or .heatFlux
    var heatingValue: Double = 10.0 /// [ºC] for ΔT, [W/m²] for heatFlux
    
    /// Реальное вещество (c вычисляемыми неизменяемыми свойства)
    var substance: Substance = .custom  /// по умолчанию
    /// Виртуальное вещество (с произвольными изменяемыми свойствами)
    var customFluidProperties: FluidProperties = .custom
    /// Свойства вещества
    var currentProperties: FluidProperties {
        switch substance {
        case .custom: return customFluidProperties
        case .water: return .water
        case .eicosane: return .eicosane
        case .docosane: return .docosane
        case .wax56: return .wax56
        case .air: return .air
        }
    }
    
    // Параметры управления модельным временем (уравнения НС)
    
    /// Ограничение по времени моделирования [s]
    var maxTime: Double = 60
    /// Временной шаг (dt)  в уравнениях НС  Δt [s]
    var timeStep: Double = 0.001
    /// Шаг занесения результатов в историю [s] > Δt
    var timeGap: Double = 0.2
    /// Масштабирование времени при плавлении
    var timeScale: Double = 1.0
    
    // Управление итерациями для давления
    var maxIterations: Int = 250 /// для давления
    var relaxationFactor: Double = 0.55 /// для давления
    var criticalError: Double = 1e-4 /// критическая ошибка

    // Диагностика и история
    var countsLimit: Int = 3000 /// лимит шагов для диагностики
    var maxHistorySteps: Int = 1000 /// лимит кадров  истории

    // Число Куранта (CFL)
    var hiStabLimit: Double = 0.38 /// верхний лимит для CFL
    var lowStabLimit: Double = 0.28 /// нижний лимит для числа  CFL

    // Управление процессом плавления
    
    /// ВКЛ/ВЫКЛ  режим расчета плавления
    var allowMelt = false
    /// Шаг начала моделирования плавления
    var startMeltingStep: Int = 1
    /// Начальная толщина расплава (тест) [m]
    var initMeltWidth = 0.02
    /// Лимит приращения среднего объёма расплава W/W₀
    ///
    /// Для остановки расчетов.
    var meltVolumeLimit = 1.5
    
    // Опции решения уравнений (переключатели)
    var useAdaptiveRelax = true /// настраиваемая релаксация для p
    var useEnthalpyMethod = false /// использовать метод EPM
    var useConcurrence = false /// многопоточность для остального
    var useParallelDiffusion = false /// многопоточность для дифф.
    var useParallelPressure = false /// многопоточность для давления
    var useStephanScheme = false /// схема расчета q front, q wall, C¹, P³
    var useNeiman = false /// ГУ для Т при касании фронта правого края
    var zeroStoneConductivity = false /// использовать α = 0  в камне
    var useHotFlux = false /// какой тепловой поток учитывать?
    var useNormalFrontDeriv = false /// C² (2-й порядок по нормали к Tm)
    
    /// Комментарий к решению, включается в  файл истории
    var comment: String = ""

    /// Интервал плавления для метода EPM  ≈ 0.01÷0.1
    ///
    /// Количество пористой среды, меньше которой - фаза  твердая
    var dTm = 0.01
    
    // Управление вынужденной конвекцией
    var useWind: Bool = false /// использовать входящий поток
    var windSpeed: Double = 0.03/// скорость входящего потока [m/s]
    var windAngle: Double = 0.0/// угол входящего потока [degrees]
    /// границы вдува относительно высоты области
    var y_start = 0.4, y_end = 0.6
    /// температурный напор (Tin - Twall)  [℃]
    var windDeltaTemp: Double = 10.0
    var leftSink: Bool = false /// сток  влево (true) или верх/низ (false)
}
