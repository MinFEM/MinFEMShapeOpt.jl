"""
$(TYPEDEF)

Stores reduced version of [OptimizationMesh](@ref) holding values required from initial mesh.
Is supposed to be initialized with corresponding constructor.

# Fields
$(TYPEDFIELDS)
"""
mutable struct InitalMeshValues
    "Coordinates of all mesh nodes"
    coordinates::Array{Array{Float64,1},1}

    "Barycenter of the domain"
    barycenter::Array{Float64,1}

    "Volume of the domain"
    volume::Float64
end

"""
$(TYPEDSIGNATURES)

Constructor for corresponding type, based on previously exiting [OptimizationMesh](@ref).
"""
InitalMeshValues(om::OptimizationMesh) = InitalMeshValues(
    deepcopy(om.mesh.Nodes),
    copy(om.barycenter),
    copy(om.volume)
)

"""
$(TYPEDEF)


Stores reduced version of FlowSolver holding values required from inital flow.
Is supposed to be initialized with corresponding constructor.

# Fields
$(TYPEDFIELDS)
"""
mutable struct InitalFlowValues
    "Flow velocity at the nodes"
    velocity::Array{Float64,1}
    
    "Flow pressure at the nodes"
    pressure::Array{Float64,1}
    
    "Time required to compute flow"
    time::Float64
end

"""
$(TYPEDSIGNATURES)

Constructor for corresponding type, based on previously exiting FlowSolver.
"""
InitalFlowValues(fs::FlowSolver) = InitalFlowValues(
    copy(fs.v),
    copy(fs.p),
    copy(fs.time)
)

"""
$(TYPEDEF)

Wrapper type to store values related to the initial configuration,
covering domain and flow.

# Fields
$(TYPEDFIELDS)
"""
mutable struct InitialValues
    "Inital mesh values"
    mesh::InitalMeshValues
    
    "Inital flow values"
    flow::InitalFlowValues
end

"""
$(TYPEDSIGNATURES)

Constructor for corresponding type,
based on previously exiting [OptimizationMesh](@ref) and FlowSolver.
"""
InitialValues(om::OptimizationMesh, fs::FlowSolver) = InitialValues(
    InitalMeshValues(om),
    InitalFlowValues(fs)
)

"""
$(TYPEDSIGNATURES)

Updates the nodes in the [OptimizationMesh](@ref)
such that it is reset to the initial state.
"""
function update_mesh!(om::OptimizationMesh, iv::InitialValues)
    update_mesh!(om.mesh, iv.mesh.coordinates)
end

"""
$(TYPEDSIGNATURES)

Updates the values in the FlowSolver
such that it is reset to the initial state.
"""
function set_result!(fs::FlowSolver, iv::InitialValues)
    set_result!(fs, iv.flow.velocity, iv.flow.pressure, iv.flow.time)
end

"""
$(TYPEDSIGNATURES)

Updates the values in the [OptimizationMesh](@ref) and the FlowSolver
such that it is reset to the initial state.
Also handles corresponding invalidation of [ExtensionProblem](@ref)
if the underlying objects are changed.
"""
function refresh!(
    om::OptimizationMesh,
    fs::FlowSolver,
    ex::ExtensionProblem,
    iv::InitialValues
)
    update_mesh!(om, iv)
    set_result!(fs, iv)
    invalidate!(ex)
end

"""
$(TYPEDSIGNATURES)

Computes error in the barycenter and the volume of the [OptimizationMesh](@ref)
based on the [InitialValues](@ref).
"""
function compute_error(mesh::OptimizationMesh, iv::InitialValues)
    e = mesh.barycenter .- iv.mesh.barycenter
    push!(e, mesh.volume - iv.mesh.volume)
    return e
end
