"""
$(TYPEDEF)
    
Type to describe a shape optimization problem
with objective functional, sensitivity, and derivative.
Should not be initialized directly but via wrapping constructions,
e.g., [AugmentedStokesEnergyDissipationProblem](@ref),
which ensure proper signatures of the functions.

# Fields
$(TYPEDFIELDS)
"""
mutable struct OptimizationProblem
    "Function to compute shape functional"
    functional::Function

    "Function to compute shape sensitivity"
    sensitivity::Function

    "Function to compute shape derivative"
    derivative::Function
end

"""
$(TYPEDSIGNATURES)
    
Constructor for [OptimizationProblem](@ref) that represents the energy dissipation
caused by an obstacle located centrally in a Stokes flow,
where the barycenter and the volume are fixed.
"""
AugmentedStokesEnergyDissipationProblem() = 
    OptimizationProblem(
        stokes_augmented_functional,
        stokes_augmented_sensitivity,
        stokes_augmented_derivative
    )

"""
$(TYPEDSIGNATURES)
    
Constructor for [OptimizationProblem](@ref) that represents the energy dissipation
caused by an obstacle located on the boundary of a Stokes flow
and no further geometric constraints are prescribed.
"""
FixedNodeStokesEnergyDissipationProblem() = 
    OptimizationProblem(
        stokes_fixednode_functional,
        stokes_fixednode_sensitivity,
        stokes_fixednode_derivative
    )

"""
$(TYPEDSIGNATURES)
    
Returns multi-vector that contains the scalar sensitivity mapped in normal direction
on all relevant quadrature points of the given boundary elements.
"""
function tonormal(
    gamma::Vector{Float64},
    mesh::Mesh,
    boundaryelements::Set{Int64},
    order::Int64
)
    n = mesh.nboundelems

    eta = outernormalvector(mesh, boundaryElements=boundaryelements)
    nQuadPoints = length(quadrature_points(mesh.d - 1, order))
    etaQuadPoints = prolong_multivector(eta, n, nQuadPoints, block=mesh.d)

    return prolong_multivector(gamma, n * nQuadPoints, mesh.d) .* etaQuadPoints
end

"""
$(TYPEDSIGNATURES)
    
Returns value of the energy dissipation functional for a Stokes flow.
"""
function stokes_energydissipation_objective(
    mesh::Mesh,
    v::AbstractVector{Float64}
)
    D = assemble_derivativematrix(mesh, qdim=mesh.d)
    f = restrict_multivector((D * v) .^ 2, mesh.nelems, mesh.d^2)
    w = assemble_weightmultivector(mesh)
    
    return sum(w .* f)
end

"""
$(TYPEDSIGNATURES)
    
Returns value of the Lagrange term for a fixed barycenter.
"""
function barycenter_lagrangeterm(
    lambda_bc::AbstractVector{Float64},
    bc::Vector{Float64},
    ibc::Vector{Float64}
)
    return dot(lambda_bc, bc .- ibc)
end

"""
$(TYPEDSIGNATURES)
    
Returns value of the Lagrange for a fixed volume.
"""
function volume_lagrangeterm(
    lambda_vol::Float64,
    vol::Float64,
    ivol::Float64
)
    return lambda_vol * (vol - ivol)
end

"""
$(TYPEDSIGNATURES)
    
Returns value of the penalty term for a fixed barycenter.
"""
function barycenter_penaltyterm(
    rho_bc::AbstractVector{Float64},
    bc::Vector{Float64},
    ibc::Vector{Float64}
)
    return 0.5 * dot(rho_bc, (bc .- ibc).^2)
end

"""
$(TYPEDSIGNATURES)
    
Returns value of the penalty term for a fixed volume.
"""
function volume_penaltyterm(
    rho_vol::Float64,
    vol::Float64,
    ivol::Float64
)
    return 0.5 * rho_vol * (vol - ivol)^2
end

"""
$(TYPEDSIGNATURES)
    
Returns value of the augmented Lagrange functional for the energy dissipation
of an obstacle in a Stokes flow with fixed barycenter and volume constraints.
"""
function stokes_augmented_functional(
    mesh::Mesh,
    v::AbstractVector{Float64},
    lambda_bc::AbstractVector{Float64}, 
    lambda_vol::Float64,
    rho_bc::Vector{Float64},
    rho_vol::Float64,
    bc::Vector{Float64},
    vol::Float64,
    ibc::Vector{Float64},
    ivol::Float64
)

    obj = stokes_energydissipation_objective(mesh, v)

    p_bc = barycenter_penaltyterm(rho_bc, bc, ibc)
    l_bc = barycenter_lagrangeterm(lambda_bc, bc, ibc)

    p_vol = volume_penaltyterm(rho_vol, vol, ivol)
    l_vol = volume_lagrangeterm(lambda_vol, vol, ivol)

    sum = obj + p_bc + l_bc + p_vol + l_vol
    
    return [sum, obj, p_bc, p_vol, l_bc, l_vol]
end

"""
$(TYPEDSIGNATURES)

Returns scalar sensitivity for shape derivative in Hadamard from
based on Schulz and Siebenborn (2016).
Note that while in Figure 1 the normal vector is sketched outward from the obstacle,
the derivatives are stated with respect to the usual outer normal vector of the domain.
This can be seen for the derivative of the objective functional,
yielding descent for a deformation that shrinks the obstacle with Vn > 0. 
"""
function stokes_augmented_sensitivity(
    mesh::Mesh,
    boundaryElements::Set{Int64},
    v::AbstractVector{Float64},
    lambda_bc::AbstractVector{Float64},
    lambda_vol::Float64,
    rho_bc::Vector{Float64},
    rho_vol::Float64,
    bc::Vector{Float64},
    vol::Float64,
    ibc::Vector{Float64},
    ivol::Float64,
    quadOrder::Int64
)

    nQuadPoints = length(quadrature_points_boundary(mesh.d, quadOrder))

    activePoints = Set{Int64}()
    if quadOrder == 1
        activePoints = boundaryElements
    else
        for el in boundaryElements
            union!(activePoints, (nQuadPoints*(el-1)+1):(nQuadPoints*el))
        end
    end

    points = quadrature_points_boundary(
        mesh,
        quadOrder,
        boundaryElements=boundaryElements
    ) 

    gamma = zeros(Float64, mesh.nboundelems * nQuadPoints)

    # Barycenter (incl. penalty) & Volume (incl. penalty)
    gammaVolume = lambda_vol + rho_vol * (vol - ivol)
    for i in activePoints
        coords = points[i]
        for j = 1:mesh.d
            fact = (1 / vol) * (lambda_bc[j] + rho_bc[j] * (bc[j] - ibc[j]))
            gamma[i] += fact * (coords[j] - bc[j])
        end
        gamma[i] += gammaVolume
    end

    # Flow term
    Dn = assemble_normalderivativematrix(
        mesh,
        boundaryElements=boundaryElements,
        qdim=mesh.d
    )
    gammaFlow = restrict_multivector((Dn * v) .^ 2, mesh.nboundelems, mesh.d)

    gamma -= prolong_multivector(gammaFlow, mesh.nboundelems, nQuadPoints)

    return gamma
end

"""
$(TYPEDSIGNATURES)
    
Returns value of the shape derivative corresponding to an augmented Lagrange functional
for the energy dissipation of an obstacle in a Stokes flow with fixed barycenter and volume constraints.
"""
function stokes_augmented_derivative(
    mesh::Mesh,
    boundaryElements::Set{Int64},
    dir::AbstractVector{Float64},
    v::AbstractVector{Float64},
    lambda_bc::AbstractVector{Float64},
    lambda_vol::Float64,
    rho_bc::Vector{Float64},
    rho_vol::Float64,
    bc::Vector{Float64},
    vol::Float64,
    ibc::AbstractVector{Float64},
    ivol::Float64,
    quadOrder::Int64
)
    
    gamma = stokes_augmented_sensitivity(
        mesh,
        boundaryElements,
        v,
        lambda_bc,
        lambda_vol,
        rho_bc,
        rho_vol,
        bc,
        vol,
        ibc,
        ivol,
        quadOrder
    )

    h = tonormal(gamma, mesh, boundaryElements, quadOrder)

    E = assemble_basismatrix_boundary(
        mesh,
        boundaryElements=boundaryElements,
        qdim=mesh.d,
        order=quadOrder
    )
    W = Diagonal(assemble_weightmultivector_boundary(mesh, qdim=mesh.d, order=quadOrder))

    return dir' * E' * W * h
end

"""
$(TYPEDSIGNATURES)
    
Returns value of the objective functional for the energy dissipation
of an obstacle in a Stokes flow without geometric constraints.
"""
function stokes_fixednode_functional(
    mesh::Mesh,
    v::AbstractVector{Float64},
    lambda_bc::AbstractVector{Float64}, 
    lambda_vol::Float64,
    rho_bc::Vector{Float64},
    rho_vol::Float64,
    bc::Vector{Float64},
    vol::Float64,
    ibc::Vector{Float64},
    ivol::Float64
)

    obj = stokes_energydissipation_objective(mesh, v)
    sum = obj
    
    return [sum, obj, 0.0, 0.0, 0.0, 0.0]
end

"""
$(TYPEDSIGNATURES)
    
Returns scalar shape sensitivity for the energy dissipation
of an obstacle in a Stokes flow without geometric constraints.
"""
function stokes_fixednode_sensitivity(
    mesh::Mesh,
    boundaryElements::Set{Int64},
    v::AbstractVector{Float64},
    lambda_bc::AbstractVector{Float64},
    lambda_vol::Float64,
    rho_bc::Vector{Float64},
    rho_vol::Float64,
    bc::Vector{Float64},
    vol::Float64,
    ibc::Vector{Float64},
    ivol::Float64,
    quadOrder::Int64
)

    nQuadPoints = length(quadrature_points_boundary(mesh.d, quadOrder))

    activePoints = Set{Int64}()
    if quadOrder == 1
        activePoints = boundaryElements
    else
        for el in boundaryElements
            union!(activePoints, (nQuadPoints*(el-1)+1):(nQuadPoints*el))
        end
    end

    points = quadrature_points_boundary(
        mesh,
        quadOrder,
        boundaryElements=boundaryElements
    ) 

    gamma = zeros(Float64, mesh.nboundelems * nQuadPoints)

    # Flow term
    Dn = assemble_normalderivativematrix(
        mesh,
        boundaryElements=boundaryElements,
        qdim=mesh.d
    )
    gammaFlow = restrict_multivector((Dn * v) .^ 2, mesh.nboundelems, mesh.d)

    gamma -= prolong_multivector(gammaFlow, mesh.nboundelems, nQuadPoints)

    return gamma
end

"""
$(TYPEDSIGNATURES)
    
Returns value of the shape derivative in the given direction
of the objective functional for the energy dissipation
of an obstacle in a Stokes flow without geometric constraints.
"""
function stokes_fixednode_derivative(
    mesh::Mesh,
    boundaryElements::Set{Int64},
    dir::AbstractVector{Float64},
    v::AbstractVector{Float64},
    lambda_bc::AbstractVector{Float64},
    lambda_vol::Float64,
    rho_bc::Vector{Float64},
    rho_vol::Float64,
    bc::Vector{Float64},
    vol::Float64,
    ibc::AbstractVector{Float64},
    ivol::Float64,
    quadOrder::Int64
)
    
    gamma = stokes_fixednode_sensitivity(
        mesh,
        boundaryElements,
        v,
        lambda_bc,
        lambda_vol,
        rho_bc,
        rho_vol,
        bc,
        vol,
        ibc,
        ivol,
        quadOrder
    )

    h = tonormal(gamma, mesh, boundaryElements, quadOrder)

    E = assemble_basismatrix_boundary(
        mesh,
        boundaryElements=boundaryElements,
        qdim=mesh.d,
        order=quadOrder
    )
    W = Diagonal(assemble_weightmultivector_boundary(mesh, qdim=mesh.d, order=quadOrder))

    return dir' * E' * W * h
end
