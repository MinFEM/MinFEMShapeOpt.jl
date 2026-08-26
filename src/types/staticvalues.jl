"""
$(TYPEDSIGNATURES)

Dummy function to resemble an update function for the inner accuracy,
where the accuracy is intended to not be modified between outer optimization loops.
"""
function constantinneraccuracy(it::Int64, eps::Float64)
    return eps
end

"""
    @enum StepsizeControl

Variable used to specify the stepsize control used in augmented lagrange.
"""
@enum StepsizeControl begin
    NONE
    LINESEARCH
    ARMIJO
end

"""
$(TYPEDSIGNATURES)
    
Returns function of the actual controlling routine for the given stepsize control.
"""
function select_step(control::StepsizeControl)
    if control === ARMIJO
        return step_armijo!
    elseif control === LINESEARCH
        return step_linesearch!
    end
    
    return step_regular!
end

"""
$(TYPEDEF)

Type to store relevant parameters for an step size control based on an Armijo line search.

# Fields
$(TYPEDFIELDS)
"""
mutable struct ArmijoParameters
    "β parameter for Armijo step size control"
    beta::Float64

    "γ parameter for Armijo step size control"
    gamma::Float64
end

"""
    ArmijoParameters(; beta::Float64 = 0.5, gamma::Float64 = 0.25)

Constructor for corresponding type, based on previously exiting [OptimizationMesh](@ref).
"""
function ArmijoParameters(; beta::Float64 = 0.5, gamma::Float64 = 0.25)
    return ArmijoParameters(beta, gamma)
end

"""
$(TYPEDEF)

Type to store all relevant static parameters as well as output paths
and configuration options for a shape optimization.
Should not be initialized directly, but only via the corresponding constructor,
which requires a necessary path and is otherwise able to provide suitable default values. 

# Fields
$(TYPEDFIELDS)
"""
mutable struct StaticValues
    "Path for file output"
    outputPath::String

    "Output file for additional information"
    informationFile::String

    "Output file for log"
    logFile::String

    "Output file for parameters"
    parameterFile::String

    "Output file for condition numbers"
    conditionFile::String

    "Switch for writing out condition numbers during iteration"
    write_condition::Bool

    "Switch for writing out sensitivity during iteration"
    write_sensitivity::Bool

    "Switch for writing out deformation during iteration"
    write_deformation::Bool

    "Switch for writing out deformation during iteration"
    write_nodes::Bool

    "Switch for writing out flow during iteration"
    write_flow::Bool

    "Switch for writing out mesh quality during iteration"
    write_quality::Bool

    "Switch for printing output to console during optimization"
    verbose::Bool

    "Tolerance for numerically reasonable descent"
    epsNumerics::Float64
    
    "Tolerance for outer optimization loop"
    epsOuterLoop::Float64

    "Tolerance for inner optimization loop"
    epsInnerLoop::Float64

    "Wrapper to obtained modified inner accuracies based on outer iteration"
    getEpsInnerLoop::Function

    "Flag if getEpsInnerLoop is custom"
    customEpsInnerLoop::Bool

    "Switch for computing tolerance relative to initial objective value"
    relativeEpsOuterLoop::Bool

    "Switch for computing tolerance relative to initial objective value"
    relativeEpsInnerLoop::Bool

    "Switch for keeping final shape of previous outer iteration"
    keepShape::Bool

    "Maximum number of iterations for outer optimization loop"
    maxIterationsOuterLoop::Int64

    "Maximum number of iterations for outer optimization loop"
    maxIterationsInnerLoop::Int64

    "Quadrature order on free boundaries"
    quadratureOrder::Int64

    "Switch for normalizing of the sensitivity in each iteration"
    normalize_sensitivity::Bool
    
    "Factor used normalization of sensitivity if flag is set"
    sensitivityNormalizationFactor::Float64

    "Intial stepsize for shape deformation"
    stepsize::Float64

    "Switch for scaling step size based on first extension"
    normalize_stepsize::Bool

    "Type of stepsize control"
    stepsizeControl::StepsizeControl

    "Maximum number of iterations for iterative stepsize controls"
    maxIterationsStepsizeControl::Int64

    "Flag for checking mesh overlapping in stepsize controls"
    checkoverlaps::Bool

    "Wrapper holding parameters for Armijo stepping"
    parameters_armijo::ArmijoParameters

    "Actual stepping fuction"
    step!::Function
end

"""
    StaticValues(
        outputPath::String;
        write_condition::Bool = false,
        write_sensitivity::Bool = false,
        write_deformation::Bool = true,
        write_nodes::Bool = true,
        write_flow::Bool = true,
        write_quality::Bool = true,
        verbose::Bool = true,
        epsNumerics::Float64 = 1e-12,
        epsOuterLoop::Float64 = 1e-6,
        epsInnerLoop::Float64 = 1e-6,
        getEpsInnerLoop::Function = constantinneraccuracy,
        relativeEpsOuterLoop::Bool = true,
        relativeEpsInnerLoop::Bool = false,
        keepShape::Bool = false,
        maxIterationsOuterLoop::Int64 = 10,
        maxIterationsInnerLoop::Int64 = 1000,
        quadratureOrder::Int64 = 3,
        normalize_sensitivity::Bool = false,
        sensitivityNormalizationFactor::Float64 = 1.0,
        stepsize::Float64 = 1e-5,
        normalize_stepsize::Bool = false,
        stepsizeControl::StepsizeControl = NONE,
        maxIterationsStepsizeControl::Int64 = 20,
        checkoverlaps::Bool = false,
        parameters_armijo::ArmijoParameters = ArmijoParameters(),
    )

Constructor for corresponding type, which holds most configuration options for the optimization.
Necessarily requires an output path and otherwise provides suitable default values.
Nevertheless, this object is recommend to be customized for each optimization problem.
"""
function StaticValues(
    outputPath::String;
    write_condition::Bool = false,
    write_sensitivity::Bool = false,
    write_deformation::Bool = true,
    write_nodes::Bool = true,
    write_flow::Bool = true,
    write_quality::Bool = true,
    verbose::Bool = true,
    epsNumerics::Float64 = 1e-12,
    epsOuterLoop::Float64 = 1e-6,
    epsInnerLoop::Float64 = 1e-6,
    getEpsInnerLoop::Function = constantinneraccuracy,
    relativeEpsOuterLoop::Bool = true,
    relativeEpsInnerLoop::Bool = false,
    keepShape::Bool = false,
    maxIterationsOuterLoop::Int64 = 10,
    maxIterationsInnerLoop::Int64 = 1000,
    quadratureOrder::Int64 = 3,
    normalize_sensitivity::Bool = false,
    sensitivityNormalizationFactor::Float64 = 1.0,
    stepsize::Float64 = 1e-5,
    normalize_stepsize::Bool = false,
    stepsizeControl::StepsizeControl = NONE,
    maxIterationsStepsizeControl::Int64 = 20,
    checkoverlaps::Bool = false,
    parameters_armijo::ArmijoParameters = ArmijoParameters(),
)
    return StaticValues(
        outputPath,
        outputPath * "information",
        outputPath * "log",
        outputPath * "parameters",
        outputPath * "conditions",
        write_condition,
        write_sensitivity,
        write_deformation,
        write_nodes,
        write_flow,
        write_quality,
        verbose,
        epsNumerics,
        epsOuterLoop,
        epsInnerLoop,
        getEpsInnerLoop,
        !(getEpsInnerLoop === constantinneraccuracy),
        relativeEpsOuterLoop,
        relativeEpsInnerLoop,
        keepShape,
        maxIterationsOuterLoop,
        maxIterationsInnerLoop,
        quadratureOrder,
        normalize_sensitivity,
        sensitivityNormalizationFactor,
        stepsize,
        normalize_stepsize,
        stepsizeControl,
        maxIterationsStepsizeControl,
        checkoverlaps,
        parameters_armijo,
        select_step(stepsizeControl)
    )
end

"""
$(TYPEDSIGNATURES)

Workaround function to rescale step size, which is hence technically not static after initialization.
Is required if the step size is intended to be rescale based on the first deformation field of an optimization.
"""
function scale_stepsize!(sv::StaticValues, factor::Float64)
    sv.stepsize /= factor
end
