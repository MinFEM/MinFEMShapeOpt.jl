"""
$(TYPEDSIGNATURES)

Wrapper for updating [AugmentationParameters](@ref) based on the geometric constraint errors
determined by the current [OptimizationMesh](@ref) and the [InitialValues](@ref). 
"""
function update!(
    ap::AugmentationParameters,
    mesh::OptimizationMesh,
    iv::InitialValues
)
    return update!(ap, mesh.barycenter, mesh.volume, iv.mesh.barycenter, iv.mesh.volume)
end

"""
$(TYPEDSIGNATURES)

Wrapper for validation if the geometric constraint errors
determined by the current [OptimizationMesh](@ref) and the [InitialValues](@ref)
fulfill the prescribed accuracies. 
"""
function isaccurate(
    ap::AugmentationParameters,
    mesh::OptimizationMesh,
    iv::InitialValues
)
    return isaccurate(ap, mesh.barycenter, mesh.volume, iv.mesh.barycenter, iv.mesh.volume)
end

"""
$(TYPEDSIGNATURES)

Wrapper to compute if parent elements of feature boundary elements overlap
with other elements in the [OptimizationMesh](@ref). 
"""
function meshfeaturehasoverlaps(om::OptimizationMesh, ex::ExtensionProblem)
    return meshboundaryhasoverlaps(om.mesh, boundaryelements=collect(ex.freeElements))
end

"""
$(TYPEDSIGNATURES)

Wrapper to map scalar sensitivity to normal vector at the required quadrature points
on the feature boundary elements. 
"""
function tonormal(gamma::Vector{Float64}, ex::ExtensionProblem)
    return tonormal(gamma, ex.mesh, ex.freeElements, ex.quadrature_order)
end

"""
$(TYPEDSIGNATURES)

Wrapper to return shape functional in given [OptimizationProblem](@ref). 
"""
function shapefunctional(
    p::OptimizationProblem,
    om::OptimizationMesh,
    fs::FlowSolver,
    ap::AugmentationParameters,
    iv::InitialValues
)

    return p.functional(
        om.mesh,
        fs.v,
        ap.lambda_bc,
        ap.lambda_vol,
        ap.rho_bc,
        ap.rho_vol,
        om.barycenter,
        om.volume,
        iv.mesh.barycenter,
        iv.mesh.volume
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper to return shape sensitivity in given [OptimizationProblem](@ref). 
"""
function shapesensitivity(
    p::OptimizationProblem,
    om::OptimizationMesh,
    ex::ExtensionProblem,
    fs::FlowSolver,
    ap::AugmentationParameters,
    iv::InitialValues
)

    return p.sensitivity(
        om.mesh,
        ex.freeElements,
        fs.v,
        ap.lambda_bc,
        ap.lambda_vol,
        ap.rho_bc,
        ap.rho_vol,
        om.barycenter,
        om.volume,
        iv.mesh.barycenter,
        iv.mesh.volume,
        ex.quadrature_order
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper to return shape derivative in given [OptimizationProblem](@ref). 
"""
function shapederivative(
    p::OptimizationProblem,
    om::OptimizationMesh,
    ex::ExtensionProblem,
    fs::FlowSolver,
    ap::AugmentationParameters,
    iv::InitialValues,
    sv::StaticValues
)

    return p.derivative(
        om.mesh,
        ex.freeElements,
        sv.stepsize * ex.v,
        fs.v,
        ap.lambda_bc,
        ap.lambda_vol,
        ap.rho_bc,
        ap.rho_vol,
        om.barycenter,
        om.volume,
        iv.mesh.barycenter,
        iv.mesh.volume,
        ex.quadrature_order
    )
end
