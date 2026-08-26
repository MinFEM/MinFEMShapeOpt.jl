"""
$(TYPEDEF)
    
Type for mesh that is equipped with its barycenter and volume.
This is convenient as these parameters are frequently used
for the handling of geometric constraints during the optimization.
In particular, the parameters are update if the mesh is updated.
Hence, the object should not be initialized directly, but via the given Constructor,
and also only modified by appropriate invalidating functions.

# Fields
$(TYPEDFIELDS)
"""
mutable struct OptimizationMesh
    "Actual mesh"
    mesh::Mesh
    
    "Barycenter of the mesh"
    barycenter::Array{Float64,1}
    
    "Volume of the mesh"
    volume::Float64
end

"""
$(TYPEDSIGNATURES)

Constructor for corresponding type, based on previously exiting Mesh.
"""
OptimizationMesh(mesh::Mesh) = OptimizationMesh(mesh, barycenter(mesh), volume(mesh))

"""
$(TYPEDSIGNATURES)

Recomputes barycenter and volume values.
Always required to be called if the underlying mesh is altered.
"""
function refresh!(om::OptimizationMesh)
    om.barycenter = barycenter(om.mesh)
    om.volume = volume(om.mesh)
end

"""
$(TYPEDSIGNATURES)

Updates underlying mesh. Then recomputes barycenter and volume values.
"""
function set_mesh!(om::OptimizationMesh, mesh::Mesh)
    om.mesh = mesh
    refresh!(om)
end

"""
$(TYPEDSIGNATURES)

Exports underlying mesh to given `fileName`.
"""
function export_mesh(om::OptimizationMesh, fileName::String)
    export_mesh(om.mesh, fileName)
end

"""
$(TYPEDSIGNATURES)

Updates underlying mesh of the [OptimizationMesh](@ref)
based on a given array of coordinates for the nodes.

Warning: The barycenter and the volume are not recomputed.
"""
function update_mesh!(om::OptimizationMesh, c::Array{Array{Float64,1},1})
    update_mesh!(om.mesh, c)
end

"""
$(TYPEDSIGNATURES)

Updates underlying mesh based of the [OptimizationMesh](@ref)
on the nodes of a second [OptimizationMesh](@ref).

Warning: The barycenter and the volume are not recomputed.
"""
function update_mesh!(om::OptimizationMesh, source::OptimizationMesh)
    update_mesh!(om.mesh, source.mesh.Nodes)
end

"""
    deform_mesh!(
        om::OptimizationMesh,
        v::AbstractVector{Float64};
        t::Float64 = 1.0
    ) -> OptimizationMesh

Wrapper function to deform the underlying mesh of the [OptimizationMesh](@ref)
by a (scaled) deformation vector field.
"""
function deform_mesh!(om::OptimizationMesh, v::AbstractVector{Float64}; t::Float64=1.0)
    deform_mesh!(om.mesh, v, t=t)
    refresh!(om)
end

"""
$(TYPEDSIGNATURES)

Deforms an [OptimizationMesh](@ref) by updating the node coordinates
based on a second [OptimizationMesh](@ref).
"""
function deform_mesh!(om::OptimizationMesh, source::OptimizationMesh)
    om.mesh.Nodes = copy(source.mesh.Nodes)
    om.barycenter = copy(source.barycenter)
    om.volume = copy(source.volume)
end

"""
    deform_mesh(
        om::OptimizationMesh,
        v::AbstractVector{Float64};
        t::Float64 = 1.0
    ) -> OptimizationMesh

Wrapper function to create a new [OptimizationMesh](@ref),
where the underlying mesh is deformed by a (scaled) deformation vector field.
"""
function deform_mesh(
    om::OptimizationMesh,
    v::AbstractVector{Float64};
    t::Float64 = 1.0
)
    return OptimizationMesh(deform_mesh(om.mesh, v, t=t))
end

"""
$(TYPEDSIGNATURES)

Wrapper function to compute ratio of inscribed and circumscribed circles
for the elements of the underlying mesh of the [OptimizationMesh](@ref).
"""
elementratio(om::OptimizationMesh) = elementratio(om.mesh)

"""
$(TYPEDSIGNATURES)

Wrapper function to compute minimal cell angles 
for the elements of the underlying mesh of the [OptimizationMesh](@ref).
"""
elementangle(om::OptimizationMesh) = elementangle(om.mesh)

"""
$(TYPEDSIGNATURES)

Writes [OptimizationMesh](@ref) as .vtk to the given `filename`.
In particular the mesh quality measured by the element ratio and minimal element angle
is written to the file as display values.
"""
function write_to_vtk(om::OptimizationMesh, filename::String)
    write_to_vtk(
        [elementratio(om), elementangle(om)],
        om.mesh,
        ["Radii-Ratio", "Minimal Interior Angle"],
        filename
    )
end

"""
$(TYPEDSIGNATURES)

Wrapper function to update mesh of the [ExtensionProblem](@ref)
based on the underlying mesh of the [OptimizationMesh](@ref).
"""
set_mesh!(ex::ExtensionProblem, om::OptimizationMesh) = set_mesh!(ex, om.mesh)

"""
$(TYPEDSIGNATURES)

Wrapper function to update mesh of the FlowSolver
based on the underlying mesh of the [OptimizationMesh](@ref).
"""
set_mesh!(fs::FlowSolver, om::OptimizationMesh) = set_mesh!(fs, om.mesh)

"""
$(TYPEDSIGNATURES)

Manually sets node coordinates in underlying mesh of the FlowSolver
to the coordinates of the nodes in the underlying mesh of the [OptimizationMesh](@ref).

Note: Assumes that both meshes are created from the same file
or have at least the same structure. 
"""
function set_nodes!(fs::FlowSolver, om::OptimizationMesh)
    fs.mesh.Nodes = om.mesh.Nodes
    invalidate!(fs)
end

"""
$(TYPEDSIGNATURES)

Manually sets node coordinates in underlying mesh of the [ExtensionProblem](@ref)
to the coordinates of the nodes in the underlying mesh of the [OptimizationMesh](@ref).

Note: Assumes that both meshes are created from the same file
or have at least the same structure. 
"""
function set_nodes!(ex::ExtensionProblem, om::OptimizationMesh)
    ex.mesh.Nodes = om.mesh.Nodes
    invalidate!(ex)
end

"""
$(TYPEDSIGNATURES)

Extracts node coordinates from underlying mesh.
"""
function extract_nodes(om::OptimizationMesh)
    return copy(om.mesh.Nodes)
end

"""
$(TYPEDSIGNATURES)

Exports coordinates of the nodes of the underlying mesh to the given `fileName`.
"""
function export_nodes(om::OptimizationMesh, fileName::String)
    if !endswith(fileName,".txt")
        fileName = fileName * ".txt"
    end

    open(fileName, "w") do file
        write(file, "\$COORDS\n")
        for i = 1:om.mesh.nnodes
            write(file, string(i))
            for j = 1:om.mesh.d
                write(file, " ", string(om.mesh.Nodes[i][j]))
            end
            for j = (om.mesh.d+1):3
                write(file, " ", string(0))
            end
            write(file,"\n")
        end
    end
end

"""
$(TYPEDSIGNATURES)

Reads coordinates of nodes from a file written by [export_nodes](@ref).
Can be used to restore a deformed mesh, if the underlying initial mesh configuration is known.
"""
function read_nodes(filename::String, dim::Int64)
    coords = Array{Array{Float64,1},1}()

    f = open(filename)
    
    while (!eof(f) && (l = readline(f)) != "\$COORDS")
    end

    while (!eof(f))
        l = readline(f)
        a = split(l, " ")

        ci = Array{Float64,1}()
        for i = 1:dim
            push!(ci, parse(Float64, a[i+1]))
        end

        push!(coords, ci)      
    end

    close(f)

    return coords
end

"""
$(TYPEDSIGNATURES)

Simple wrapper function to compute (degenerated) cross product in two spatial dimensions.
"""
function cross2d(x::Array{Float64,1},y::Array{Float64,1})
    return x[1]*y[2] - x[2]*y[1]
end

"""
$(TYPEDSIGNATURES)

Returns true if two triangles spanned by the given coordinates overlap.
"""
function elementoverlap(
    coords1::Array{Array{Float64,1},1},
    coords2::Array{Array{Float64,1},1}
)
    for c1 in coords1
        rot1 = cross2d(coords2[2]-coords2[1], c1-coords2[1])
        rot2 = cross2d(coords2[3]-coords2[2], c1-coords2[2])
        rot3 = cross2d(coords2[1]-coords2[3], c1-coords2[3])

        if (rot1 > 0 && rot2 > 0 && rot3 > 0) || (rot1 < 0 && rot2 < 0 && rot3 < 0)
            return true
        end
    end

    return false
end

"""
    meshhasoverlaps(mesh::Mesh; elements::Union{Vector{Int64},Missing}=missing)    
    meshhasoverlaps(om::OptimizationMesh; elements::Union{Vector{Int64},Missing}=missing)

Returns true if any two element, i.e., triangles, in the given mesh overlap.
Can be restricted to some elements if vector of corresponding ids is passed.
"""
function meshhasoverlaps(
    mesh::Mesh;
    elements::Union{Vector{Int64},Missing}=missing
)
    if ismissing(elements)
        elements = collect(1:mesh.nelems)
    end

    for (id, el) in pairs(mesh.Elements[elements])
        coords1 = mesh.Nodes[el]
        for other in mesh.Elements[1:end .!= id]
            coords2 = mesh.Nodes[other]
                
            if elementoverlap(coords1, coords2)
                return true
            end
        end
    end

    return false
end

function meshhasoverlaps(
    om::OptimizationMesh;
    elements::Union{Vector{Int64},Missing}=missing
)
    return meshhasoverlaps(om.mesh, elements=elements)
end

"""
    meshboundaryhasoverlaps(
        mesh::Mesh;
        boundaryelements::Union{Vector{Int64},Missing} = missing
    )    
    meshboundaryhasoverlaps(
        om::OptimizationMesh;
        boundaryelements::Union{Vector{Int64},Missing} = missing
    )

Returns true if any of the boundary parent elements overlaps with another element.
Can be restricted to some boundary elements if vector of corresponding ids is passed.
"""
function meshboundaryhasoverlaps(
    mesh::Mesh;
    boundaryelements::Union{Vector{Int64},Missing} = missing
)
    if ismissing(boundaryelements)
        boundaryelements = collect(1:mesh.nboundelems)
    end

    return meshhasoverlaps(mesh, elements=mesh.ParentElements[boundaryelements])
end

function meshboundaryhasoverlaps(
    om::OptimizationMesh;
    boundaryelements::Union{Vector{Int64},Missing} = missing
)
    return meshboundaryhasoverlaps(om.mesh, boundaryelements=boundaryelements)
end
