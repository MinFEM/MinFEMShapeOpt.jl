"""
$(TYPEDEF)
    
Type for an extension method carrying all necessary parameters
for the different possible extensions provided via
the function pointer solve.
Should not be initialized directly but via wrapping constructions,
e.g., [LaplaceExtensionOperator](@ref).    

# Fields
$(TYPEDFIELDS)
"""
mutable struct ExtensionOperator
    "Function to compute extension based on mesh, boundaries and source term"
    solve::Function

    "Accuracy of the extension"
    eps::Union{Missing,Float64}
    "Parameter for p-Laplace solver"
    p::Union{Missing,Float64}
    "Stepsize for p-Laplace solver"
    stepsize::Union{Missing,Stepsize}
    "Flag for harmonic lifting in p-Laplace"
    harmoniclifting::Union{Missing,Bool}
end

"""
$(TYPEDSIGNATURES)
    
Constructs [ExtensionOperator](@ref) for Laplace extension problem.
"""
function LaplaceExtensionOperator()
    return ExtensionOperator(
        extension_laplace!,
        1e-16,
        2.0,
        missing,
        missing
    )
end

"""
    PLaplaceExtensionOperator(;
        eps::Float64 = 1e-6,
        p::Float64 = 2.1,
        stepsize::Stepsize = ADAPTIVE,
        harmoniclifting::Bool = true
    ) -> ExtensionOperator
    
Constructs [ExtensionOperator](@ref) for p-Laplace extension problem.
"""
function PLaplaceExtensionOperator(;
    eps::Float64 = 1e-6,
    p::Float64 = 2.1,
    stepsize::Stepsize = ADAPTIVE,
    harmoniclifting::Bool = true
)
    return ExtensionOperator(
        extension_plaplace!,
        eps,
        p,
        stepsize,
        harmoniclifting
    )
end

"""
$(TYPEDEF)

Type for the description of an extension problem containing the meshed computational
domain, boundary condtions and the operator. After solving via the operator with the
current data it also holds the result and information on the solution process.
If the inital data is changed, the result will be invalidated.

# Fields
$(TYPEDFIELDS)
"""
mutable struct ExtensionProblem
    "Meshed computational domain"
    mesh::Mesh

    "Fixed boundary with Dirichlet condition"
    fixedBoundary::Set{Boundary}

    "Fixed boundary nodes with Dirichlet condition"
    fixedNodes::Set{Int64}

    "Fixed boundary elements with Dirichlet condition"
    fixedElements::Set{Int64}

    "Free boundary with Neumann condition"
    freeBoundary::Set{Boundary}

    "Free boundary nodes with Neumann condition"
    freeNodes::Set{Int64}

    "Free boundary elements with Neumann condition"
    freeElements::Set{Int64}

    "Discrete Dirichlet condition on nodes"
    g::AbstractVector{Float64}

    "Discrete Neumann condition on quadrature points"
    h::AbstractVector{Float64}

    "Attached nodes for fixed node optimization"
    attachedNodes::Set{Int64}

    "Quadrature order used on free boundary"
    quadrature_order::Int64

    "Switch for logging condtion numbers"
    log_conditions::Bool

    "Temporary file name for logging condition numbers"
    tracking_file::Union{String,Missing}

    "Extension Operator"
    op::ExtensionOperator

    "Resulting extension field"
    v::Union{Missing,Vector{Float64}}

    "Required solution time"
    time::Union{Missing,Float64}

    "Required iterations with number of entries dependent on extension operator type"
    iterations::Union{Missing,Vector{Int64}}

    "Condition numbers of linear systems during iteration
        with number of entries dependend on extension operator type"
    conditions::Union{Missing,ExtensionConditionData}

    "Previously computed extension field if available. Could be used as an initial guess."
    previous_v::Union{Missing,Vector{Float64}}
end

"""
    ExtensionProblem(
        mesh::Mesh,
        fixedBoundary::Set{Boundary},
        g::AbstractVector{Float64},
        op::ExtensionOperator;
        freeBoundary::Set{Boundary} = Set{Boundary}(),
        h::AbstractVector{Float64} = Vector{Float64}(),
        attachedNodes::Set{Int64} = Set{Int64}(),
        quadrature_order::Int64 = 3,
        tracking_file::Union{String,Missing} = missing
    ) -> ExtensionProblem
    
Constructor for initial [ExtensionProblem](@ref) without solution information.
"""
function ExtensionProblem(
    mesh::Mesh,
    fixedBoundary::Set{Boundary},
    g::AbstractVector{Float64},
    op::ExtensionOperator;
    freeBoundary::Set{Boundary} = Set{Boundary}(),
    h::AbstractVector{Float64} = Vector{Float64}(),
    attachedNodes::Set{Int64} = Set{Int64}(),
    quadrature_order::Int64 = 3,
    tracking_file::Union{String,Missing} = missing
)
    fixedNodes = extract_nodes(fixedBoundary)
    fixedElements = extract_elements(fixedBoundary)
    freeNodes = extract_nodes(freeBoundary)
    freeElements = extract_elements(freeBoundary)

    for node in attachedNodes
        push!(fixedNodes, node)
        delete!(freeNodes, node)
        g[mesh.d*(node-1)+1 : mesh.d*node] .= 0.0
    end


    return ExtensionProblem(
        mesh,
        fixedBoundary,
        fixedNodes,
        fixedElements,
        freeBoundary,
        freeNodes,
        freeElements,
        g,
        h,
        attachedNodes,
        quadrature_order,
        !ismissing(tracking_file),
        tracking_file,
        op,
        missing,
        missing,
        missing,
        missing,
        missing
    )
end

"""
$(TYPEDSIGNATURES)

Removes result, i.e. extension field, time and iteration, from given ExtensionProblem.
"""
function invalidate!(ex::ExtensionProblem)
    ex.previous_v = copy(ex.v)
    ex.v = missing
    ex.time = missing
    ex.iterations = missing
    ex.conditions = missing
end

"""
$(TYPEDSIGNATURES)

Updates mesh and then invalidates the solution.
"""
function set_mesh!(ex::ExtensionProblem, mesh::Mesh)
    ex.mesh = mesh
    invalidate!(ex)
end

"""
$(TYPEDSIGNATURES)

Updates fixed boundary and then invalidates the solution.
"""
function set_boundary_fixed!(ex::ExtensionProblem, boundary::Set{Boundary})
    ex.fixedBoundary = boundary
    ex.fixedNodes = extract_nodes(boundary)
    ex.fixedElements = extract_elements(boundary)
    invalidate!(ex)
end

"""
$(TYPEDSIGNATURES)

Updates free boundary and then invalidates the solution.
"""
function set_boundary_free!(ex::ExtensionProblem, boundary::Set{Boundary})
    ex.freeBoundary = boundary
    ex.freeNodes = extract_nodes(boundary)
    ex.freeElements = extract_elements(boundary)
    invalidate!(ex)
end

"""
$(TYPEDSIGNATURES)

Updates fixed boundary and then invalidates the solution.
"""
function set_condition_fixed!(ex::ExtensionProblem, g::Vector{Float64})
    ex.g = g
    invalidate!(ex)
end

"""
$(TYPEDSIGNATURES)

Updates free boundary and then invalidates the solution.
"""
function set_condition_free!(ex::ExtensionProblem, h::Vector{Float64})
    ex.h = h
    invalidate!(ex)
end

"""
$(TYPEDSIGNATURES)

Updates quadrature order and then invalidates the solution.
"""
function set_quadratureorder!(ex::ExtensionProblem, order::Int64)
    ex.quadrature_order = order
    invalidate!(ex)
end

"""
$(TYPEDSIGNATURES)

Solves extension problem by calling the internal routine of its operator.
"""
function solve!(ex::ExtensionProblem)
    ex.op.solve(ex)
end

"""
$(TYPEDSIGNATURES)

Returns the maximum of the Euclidean norm of the deformation field. 
"""
function get_maxnorm(ex::ExtensionProblem)
    return maximum(sqrt.(restrict_multivector(ex.v.^2, ex.mesh.nnodes, ex.mesh.d)))
end

"""
    write_to_vtk(ex::ExtensionProblem, file_name::String [, t::Float64])

Writes extension field of a solved problem to .vtu-file under the given file_name.
If an additional scaling t is specified, a scaled verion is added to the file.
"""
function write_to_vtk(ex::ExtensionProblem, file_name::String)
    if !ismissing(ex.time)
        write_to_vtk(ex.v, ex.mesh, "v", file_name, qdim=ex.mesh.d)
    else
        throw(MissingException("No extension solution available to write."))
    end
end

function write_to_vtk(ex::ExtensionProblem, file_name::String, t::Float64)
    if !ismissing(ex.time)
        write_to_vtk([ex.v, ex.v .* t], ex.mesh, ["vₑ", "v"],
                                file_name, qdim=ex.mesh.d)
    else
        throw(MissingException("No extension solution available to write."))
    end
end


"""
$(TYPEDSIGNATURES)

Solves the given extension problem as the result of one linear Laplace problem.
"""
function extension_laplace!(ex::ExtensionProblem)

    time = @elapsed begin
        dim = ex.mesh.d
        order = ex.quadrature_order

        E = assemble_basismatrix_boundary(
            ex.mesh,
            boundaryElements=ex.freeElements,
            qdim=dim,
            order=order
        )
        
        W = Diagonal(
            assemble_weightmultivector_boundary(
                ex.mesh,
                qdim=dim,
                order=order
            )
        )
        
        rhs = E' * W * ex.h
        L = assemble_laplacian(ex.mesh, qdim=dim)
        assemble_dirichletcondition!(L, ex.fixedNodes; rhs=rhs, qdim=dim, bc = ex.g)

        ex.v = L\rhs
    end

    if ex.log_conditions
        ex.conditions = process_condition_laplace(cond(L, Inf))
    end

    ex.time = time
    ex.iterations = [1]
end

"""
$(TYPEDSIGNATURES)

Solves the given extension problem as the result of a non-linear p-Laplace problem.
"""
function extension_plaplace!(ex::ExtensionProblem)
    data::PLaplaceData = solve_plaplace(
        ex.op.p,
        ex.mesh,
        ex.g,
        ex.fixedBoundary,
        eps = ex.op.eps,
        stepsize = ex.op.stepsize,
        useharmonicprolongation = ex.op.harmoniclifting,
        h = ex.h,
        neumann_boundary = ex.freeBoundary,
        fixed_nodes = ex.attachedNodes,
        qdim = ex.mesh.d,
        kappa = 10.0,
        maxiterations = 300000,
        verbose = false,
        logfile = ex.tracking_file,
        logcondition = ex.log_conditions
    )

    if data.Naux < 0 || data.Nmain < 0
        throw(ErrorException("p-Poisson extension failed with message: $(data.msg)."))
    end

    ex.v = data.v
    ex.time = data.taux + data.tmain
    ex.iterations = [data.Naux, data.Nmain]

    if ex.log_conditions
        ex.conditions = process_condition_plaplace(
            read_algorithmlog(ex.tracking_file)
        )
        rm(ex.tracking_file)
    end
end

"""
$(TYPEDSIGNATURES)

Return combined sum of iterations of extension required multiple processes.
"""
function itrsum(val::Union{Missing,Vector{Int64}})
    if ismissing(val)
        return 0
    end

    return sum(convert(Vector{Int64}, val))
end
