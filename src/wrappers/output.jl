"""
$(TYPEDSIGNATURES)

Wrapper for writing prefix covering static parameters to parameter log. 
"""
function write_parameterlog_prefix_static(sv::StaticValues)
    write_parameterlog_prefix_static(
        sv.parameterFile,
        sv.epsOuterLoop,
        sv.epsInnerLoop,
        sv.epsNumerics,
        sv.relativeEpsOuterLoop,
        sv.relativeEpsInnerLoop,
        sv.customEpsInnerLoop,
        sv.maxIterationsOuterLoop,
        sv.maxIterationsInnerLoop,
        sv.keepShape,
        sv.quadratureOrder,
        sv.stepsize,
        @sprintf("%s", sv.stepsizeControl),
        sv.normalize_stepsize,
        sv.maxIterationsStepsizeControl,
        sv.checkoverlaps,
        sv.stepsizeControl === ARMIJO ?  sv.parameters_armijo.beta : missing,
        sv.stepsizeControl === ARMIJO ? sv.parameters_armijo.gamma : missing,
        sv.normalize_sensitivity ? sv.sensitivityNormalizationFactor : missing
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper for writing prefix covering extension related parameters to parameter log. 
"""
function write_parameterlog_prefix_extension(
    sv::StaticValues, 
    op::ExtensionOperator
)
    write_parameterlog_prefix_extension(
        sv.parameterFile,
        op.eps,
        op.p,
        op.stepsize,
        op.harmoniclifting
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper for writing prefix covering augmentation related parameters to parameter log. 
"""
function write_parameterlog_prefix_augmentation(
    sv::StaticValues, 
    ap::AugmentationParameters
)
    write_parameterlog_prefix_augmentation(
        sv.parameterFile,
        ap.eps_bc,
        ap.eps_vol,
        ap.tau_bc,
        ap.tau_vol,
        ap.rho_inc
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper for writing prefix to parameter log. 
"""
function write_parameterlog_prefix(
    sv::StaticValues,
    ex::ExtensionOperator,
    ap::AugmentationParameters
)
    write_parameterlog_prefix_static(sv)
    write_parameterlog_prefix_extension(sv,ex)
    write_parameterlog_prefix_augmentation(sv,ap)
end

"""
$(TYPEDSIGNATURES)

Wrapper for handling output of the header and the prefixes for the parameter log.
This is only written to file and not printed to the console.
"""
function output_parameterlog_header(
    sv::StaticValues,
    ex::ExtensionOperator,
    ap::AugmentationParameters
)
    clear_file(sv.parameterFile)
    write_parameterlog_prefix(sv, ex, ap)
    write_parameterlog_header(sv.parameterFile)
end

"""
$(TYPEDSIGNATURES)

Wrapper for handling output of the header for the optimization log.
This is only written to file and not printed to the console.
"""
function output_optimizationlog_header(sv::StaticValues)
    write_optimizationlog_header(sv.logFile)
end

"""
$(TYPEDSIGNATURES)

Wrapper for printing an iteration for the optimization log to the console.
"""
function print_optimizationlog(
    outer_iteration::Int64,
    inner_iteration::Int64,
    offset_iterations::Int64,
    objective::Array{Float64,1},
    derivative::Float64,
    update::Float64,
    mesh::OptimizationMesh,
    initials::InitialValues
)
    print_optimizationlog(
        outer_iteration,
        inner_iteration,
        offset_iterations,
        objective,
        derivative,
        update,
        mesh.volume,
        mesh.barycenter,
        initials.mesh.volume,
        initials.mesh.barycenter
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper for writing an iteration for the optimization log to file.
"""
function write_optimizationlog(
    outer_iteration::Int64,
    inner_iteration::Int64,
    offset_iterations::Int64,
    iterations_extension::Int64,
    objective::Array{Float64,1},
    derivative::Float64,
    update::Float64,
    tracker::SteppingTracker,
    mesh::OptimizationMesh,
    initials::InitialValues,
    sv::StaticValues
)
    write_optimizationlog(
        sv.logFile,
        outer_iteration,
        inner_iteration,
        offset_iterations,
        iterations_extension,
        tracker.iterations,
        objective,
        derivative,
        update,
        mesh.volume,
        mesh.barycenter,
        initials.mesh.volume,
        initials.mesh.barycenter
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper for handling output of an iteration for the optimization log.
This written to file and printed to the console if verbose.
"""
function output_optimizationlog(
    outer_iteration::Int64,
    inner_iteration::Int64,
    offset_iterations::Int64,
    extension_iterations::Int64,
    objective::Array{Float64,1},
    derivative::Float64,
    update::Float64,
    tracker::SteppingTracker,
    om::OptimizationMesh,
    iv::InitialValues,
    sv::StaticValues
)
    sv.verbose && print_optimizationlog(
        outer_iteration,
        inner_iteration, 
        offset_iterations,
        objective,
        derivative,
        update,
        om,
        iv
    )
    write_optimizationlog(
        outer_iteration,
        inner_iteration,
        offset_iterations,
        extension_iterations,
        objective,
        derivative,
        update,
        tracker,
        om,
        iv,
        sv
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper for handling output at the end of a loop for the optimization log.
This not written to file and only printed to the console if verbose.
"""
function output_optimizationlog_loopend(
    outer_iteration::Int64,
    objective::Array{Float64,1},
    update::Float64,
    mesh::OptimizationMesh,
    initials::InitialValues,
    sv::StaticValues
)
    sv.verbose && print_optimizationlog_loopend(
        outer_iteration,
        objective,
        update,
        mesh.volume,
        mesh.barycenter,
        initials.mesh.volume,
        initials.mesh.barycenter
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper for handling output of statistics for the optimization log.
This not written to file and only printed to the console if verbose.
"""
function output_optimizationlog_statistics(
    costs::Array{Array{Float64,1},1},
    errors::Array{Array{Float64,1},1},
    time::Float64,
    ap::AugmentationParameters,
    sv::StaticValues
)
    sv.verbose && print_optimizationlog_statistics(
        costs,
        errors,
        time,
        ap.isaugmented
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper for printing completion of one optimization loop for the parameter log to the console.
"""
function print_parameterlog(
    iteration::Int64,
    eps::Float64,
    ap::AugmentationParameters
)
    print_parameterlog(
        iteration,
        eps,
        ap.lambda_vol,
        ap.rho_vol,
        ap.lambda_bc,
        ap.rho_bc
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper for writing completion of one optimization loop for the parameter log to file.
"""
function write_parameterlog(
    iteration::Int64,
    eps::Float64,
    ap::AugmentationParameters,
    sv::StaticValues
)
    write_parameterlog(
        sv.parameterFile,
        iteration,
        eps,
        ap.lambda_bc,
        ap.lambda_vol,
        ap.rho_bc,
        ap.rho_vol
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper for handling output at completion of one optimization loop for the parameter log.
This is written to file and printed to the console if verbose.
"""
function output_parameterlog(
    iteration::Int64,
    eps::Float64,
    ap::AugmentationParameters,
    sv::StaticValues
)
    sv.verbose && print_parameterlog(iteration, eps, ap)
    write_parameterlog(iteration, eps, ap, sv)
end

"""
$(TYPEDSIGNATURES)

Wrapper for handling output during an iteration of the step size log.
This is not ritten to file and only printed to the console if verbose.
"""
function output_stepsizelog(
    iteration::Int64,
    objectives::Array{Float64,1},
    update::Float64,
    om::OptimizationMesh,
    iv::InitialValues,
    sv::StaticValues
)
    sv.verbose && print_stepsizelog(
        iteration,
        objectives,
        update,
        om.barycenter,
        om.volume,
        iv.mesh.barycenter,
        iv.mesh.volume
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper for handling output of a header for the condition log.
This is only written to file and not printed to the console.
"""
function output_conditionlog_header(sv::StaticValues)
    write_conditionlog_header(sv.conditionFile)
end

"""
$(TYPEDSIGNATURES)

Wrapper for handling output during an iteration for the condition log.
This is only written to file and not printed to the console.
"""
function output_conditionlog(
    outer_iteration::Int64,
    inner_iteration::Int64,
    offset_iterations::Int64,
    ex::ExtensionProblem,
    sv::StaticValues
)
    write_conditionlog(
        sv.conditionFile,
        outer_iteration,
        inner_iteration,
        offset_iterations,
        ex.conditions
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper for handling output of the header for the information file.
"""
function output_information_header(sv::StaticValues)
    write_information_header(sv.informationFile)
end

"""
$(TYPEDSIGNATURES)

Wrapper for handling output of a given message to the information file.
"""
function output_information(
    msg::String,
    sv::StaticValues
)
    write_information_line(msg, sv.informationFile)
end

"""
$(TYPEDSIGNATURES)

Wrapper for handling output at completion of an optimization to the information file.
"""
function output_information_completion(sv::StaticValues)
    write_information_completion(sv.informationFile)
end

"""
$(TYPEDSIGNATURES)

Wrapper for writing deformation field obtained by an [ExtensionProblem](@ref) as .vtk to a given file.
"""
function write_deformation(
    filename::String,
    scaling::Float64,
    ex::ExtensionProblem,
    sv::StaticValues
)
    if sv.write_deformation
        write_to_vtk(ex, sv.outputPath * filename, scaling)
    end
end

"""
$(TYPEDSIGNATURES)

Wrapper for writing nodes of an [OptimizationMesh](@ref) as .txt to a given file.
"""
function write_nodes(
    filename::String,
    om::OptimizationMesh,
    sv::StaticValues
)
    if sv.write_nodes
        export_nodes(om, sv.outputPath * filename)
    end
end

"""
$(TYPEDSIGNATURES)

Wrapper for a Stokes flow solution as .vtk to a given file.
"""
function write_flow(
    filename::String,
    fs::FlowSolver,
    sv::StaticValues
)
    if sv.write_flow
        write_to_vtk(fs, sv.outputPath * filename)
    end
end

"""
$(TYPEDSIGNATURES)

Wrapper for writing mesh quality measures of an [OptimizationMesh](@ref) as .vtk to a given file.
"""
function write_quality(
    filename::String,
    om::OptimizationMesh,
    sv::StaticValues
)
    if sv.write_quality
        write_to_vtk(om, sv.outputPath * filename)
    end
end
