"""
    FluidOptimization

A minimalistic Shape Optimization Toolbox for MinFEM.jl.

This package imports the following packages:
$(IMPORTS)
"""
module FluidOptimization

using PLaplace, MinFEMFlow, MinFEM
using LinearAlgebra, Printf, SparseArrays, Statistics, Dates
using DocStringExtensions

import MinFEM: 
    solve!,
    write_to_vtk,
    export_mesh,
    update_mesh!,
    deform_mesh!, 
    deform_mesh,
    extract_nodes,
    elementratio,
    elementangle

import MinFEMFlow:
    solve!,
    set_mesh!,
    set_result!,
    invalidate!

include("output/utility.jl")
include("output/information.jl")
include("output/optimizationlog.jl")
include("output/parameterlog.jl")
include("output/conditionlog.jl")
include("output/console.jl")

include("types/extensionproblem.jl")
include("types/optimizationproblem.jl")
include("types/optimizationmesh.jl")

include("types/augmentationparameters.jl")
include("types/initialvalues.jl")
include("types/staticvalues.jl")
include("types/steppingtracker.jl")

include("wrappers/output.jl")
include("wrappers/types.jl")

include("stepping.jl")
include("stokes_augmentedlagrange.jl")
include("stokes_fixednode.jl")

export  OptimizationLogData,
        ParameterLogData,
        OptimizationConditionData,
        compute_improvement,
        compute_statistics

export  read_optimizationlog,
        read_parameterlog,
        read_conditionlog,
        read_nodes

export  OptimizationProblem

export  stokes_energydissipation

export  ExtensionOperator,
        LaplaceExtensionOperator,
        PLaplaceExtensionOperator

export  set_mesh!

export  StaticValues,
        AugmentationParameters,
        InitialValues,
        StepsizeControl

for s in instances(StepsizeControl)
    @eval export $(Symbol(s))
end

export  ArmijoParameters

export  select_stepsizecontrol,
        shapefunctional,
        shapesensitivity,
        shapederivative

export  elementoverlap,
        meshhasoverlaps,
        meshboundaryhasoverlaps
        
export  solve_optimization_augmentedlagrange_stokesflow!,
        solve_optimization_stokes_fixednode!

export  stokes_energydissipation_objective

end
