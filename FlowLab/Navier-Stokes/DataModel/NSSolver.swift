//
//  NSSolver.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 06.07.2025.
//
// MARK: - Solver. Data model.

import SwiftUI
import Combine

/// Реализация решения уравнений
final class NavierStokesSolver: ObservableObject {
    
    /// Сохраняемые в историю параметры задачи
    @Published var params = SimulationParameters()
    ///Состояние процесса решения на текущем шаге
    @Published var state = SimulationState()
    /// Таймер: дата и время запуска, время расчетов
    @ObservedObject var timerManager = TimeCounterManager()

    // Координаты и шаги сетки [m]
    
    /// вычисляемый единый шаг сетки [m]
    @Published var h: Double = 0.01
    /// координаты узлов по горизонтали
    @Published var x: [Double] = []
    /// координаты узлов по вертикали
    @Published var y: [Double] = []
    /// Шаги по x: dx[i] = x[i+1] - x[i]
    @Published var dx: [Double] = []
    /// Шаги по y; dy[j] = y[j+1] - y[j]
    @Published var dy: [Double] = []
    
    // Время
    
    ///  время, соответсвующее приращению dt [s]
    @Published var t: Double = 0.0
    /// начальный шаг по времени [s]
    @Published var dt: Double = 0.001
    /// текущий шаг по времени [s]
    @Published var dt_init: Double = 0.001
    /// итерация (шаг) по решению всех уравнений
    @Published var step: Int = 0
    
    // Поля переменных (ALE + EPM)
    
    /// установить  градиент Т для начала расчетов
    @Published var useInitialGradientT = true
    
    /// горизонтальная скорость [m/s]
    @Published var u: [Double] = []
    /// вертикальная скорость [m/s]
    @Published var v: [Double] = []
    /// давление [Pa]
    @Published var p: [Double] = []
    /// температура [ºC]
    @Published var T: [Double] = []
    /// функция тока ψ, ω
    @Published var psi: [Double] = []
    
    // Переключатели и переменные для метода EPM
    
    /// доля жидкой фазы 0÷1
    @Published var liquidFraction: [Double] = []
    /// 0 - любое тело, 1 - только "камень"
    @Published var isStone: [UInt8] = []
    /// маска твердого тела
    @Published var solidMask: [UInt8] = []
    /// запрет плавления (камень)
    @Published var makeSolid = false
    ///  начальный перегрев твердого тела (камня) ΔT над T cold
    @Published var dT_stone: Double = 0.0
    
    // Фазовый переход  -> frontState, addToStatistics, coldWallState
    
    /// толщина расплава по высоте  ( ALE )
    @Published var rx: [Double] = []
    /// относительный объём расплава W̄/W₀
    @Published var rx_avg: Double = 1.0
    /// W̄/W₀ на предыдущем шаге
    @Published var rx_avg_old: Double = 1.0
    /// продвижение фронта (ALE) [m/s]
    @Published var V_melt: [Double] = []
    /// приращение  объёма [1/s]
    @Published var V_melt_avg: Double = 0
    
    // Интегральные характеристики плавления
    // здесь (в комментах) dt = dTime, t = time или t_melt_phys
    
    /// Суммарное (чистое - pure) время плавления
    @Published var t_melt_phys: Double = 0
    /// ∫ q̄ dt,  [J/m²], суммарное тепло
    @Published var q_sum: Double = 0
    /// ∫ W̄ dt,  [m•s], интегральный накопитеть W̄ толщины расплава
    /// delta sum
    @Published var W_sum: Double = 0
    /// ∫ Nu dt,  [s], интегральный накопитеть мгновенного числа Nu
    @Published var Nu_sum: Double = 0
    /// q̄ₘ, [W/m²],  мгновенный тепловой поток на фронте на шаге
    @Published var q_front: Double = 0
    /// q̄, [W/m²],  мгновенный тепловой поток на шаге
    @Published var q_bar_step = 0.0
    /// q̄", [W/m²],  средний во времени тепловой поток =  (∫ q̄ dt)/t
    @Published var q_double = 0.0
    /// Nu int ≡ Nu' - интегральное среднее Nu = (∫ Nu dt)/t
    @Published var  Nu_int = 0.0
    /// Nu q - Nu по средним тепловому потоку и толщине (опционально)
    @Published var  Nu_q = 0.0
    /// δ̄", W̄" [m], накопленная  толщина расплава = (∫ W̄ dt)/t
    @Published var delta_bar = 0.0

    /// мультипликатор для ограничений диапазона
    let mult = 3.0
    
    // Массивы для отслеживания параметров решения на каждом шаге
    
    /// q̄  на горячей стенке
    @Published var q_hotWall: [Double] = []
    /// q̄  на холодной стенке
    @Published var q_coldWall: [Double] = []
    /// Δq̄/q̄ на стенках
    @Published var q_residual: [Double] = []
    /// Упрощенная максимальная скорость
    @Published var maxVelocity: [Double] = []
    /// зависимость dt от step
    @Published var deltaTime: [Double] = []
    /// зависимость dTime от step
    @Published var timeStep: [Double] = []
    /// число Куранта от step
    @Published var stabilityParams: [Double] = []
    /// невязка p (дивергенция) от step
    @Published var pressureResiduals: [Double] = []
    /// Т̄ hot(step) - средняя температура на горячей стенке
    @Published var T_avg_hotWall: [Double] = []
    /// Мгновеное  Nu, нормированное по средней толщине расплава
    @Published var Nu_avg: [Double] = []
    /// Т̄ vol(step) - среднеобъемная температура жидкости на каждом шаге
    @Published var T_avg_volume: [Double] = []
    /// ВременнЫе точки добавления в историю
    @Published var timePoints: [Double] = []
    
    // Свойства для отслеживания сходимости и решения
    
    /// допустимая погрешность для давления
    @Published var maxPressureResidual = 0.0
    ///  лимит итераций для давления
    @Published var maxIterations = 250
    /// коэф релаксации для давления
    @Published var relaxationFactor = 0.55
    /// вычисленное число итераций для p в  шаге
    @Published var iterations = 0
    /// средне-объёмная температура расплава [ºC]
    @Published var avgTemp = 0.0
    /// вычислять avgTemp? (экономия времени)
    @Published var showAvgTemp = true
    /// погрешность при вычислении ω
    @Published var tolerancePsi = 1e-6
    /// вычисленное число итераций для  ω
    @Published var iterationsPsi = 0
    /// cсостояние загрузки ω
    @Published var isCalculatingStream = false
    
    // Стабилизация хода решения
    
    /// коэф учета диффузии
    @Published var d_Factor = 1.0
    /// переключатель схемы
    @Published var useHybridScheme = false
    /// режим "заморозки" скоростей
    @Published var isFrozen: Bool = false

    // Параметры активного объекта (тело твердой фазы, EPM)
    // для редактирования тела твердой фазы
    
    @Published var activeObjectPos = CGPoint(x: 20, y: 20)
    @Published var activeObjectSize = CGSize(width: 10, height: 10)
    @Published var activeObjectType: EditorTool = .circle
    
    // Новые вычисляемые диагностические параметры (EPM)
    
    /// адаптивный шаг при плавлении [s]
    @Published var adaptiveDtMelt = 0.001
    /// сглаживание теплового потока на фронте плавления [W/m²]
//    var q_front_prev = 0.0
    /// предыдущий объём расплава [m³]
    @Published var prevTotalLiquidVol: Double = 0.0
    
    // Очередь последних стабильных состояний для возобновления расчетов
    
    var stateBuffer: [SolverState] = []
    let bufferLimit = 10
    @Published var statusMessage: String = ""
    var stableStepCount = 0
    let accelerationThreshold = 30 // Шагов до ускорения
    
    /// Количество активных ядер процессора (он же шаг распараллеливания)
    @Published var workerCount = ProcessInfo.processInfo.activeProcessorCount
    
    /// малая константа для предотвращения деления на ноль
    let tiny = 1e-12
    
    /// активность системы
    @Published var simulationActivity: NSObjectProtocol?

    // Исходное состояние
    init() { reset() }
   
}
