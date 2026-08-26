"""
    $(TYPEDSIGNATURES)

Performs an augmented Lagrange Shape Optimization for the provided problem
using the provided parameters and configuration.
"""
function solve_optimization_augmentedlagrange_stokesflow!(
    imesh::Mesh,
    fixedBoundary::Set{Boundary},
    freeBoundary::Set{Boundary}, 
    noSlipBoundary::Set{Boundary},
    inflowBoundary::Set{Boundary},
    inflow::Function,
    exop::ExtensionOperator,
    ap::AugmentationParameters,
    sv::StaticValues
)

    totalTime = @elapsed begin

    mkpath(sv.outputPath)
    output_information_header(sv)
    output_optimizationlog_header(sv)
    output_parameterlog_header(sv, exop, ap)

    if sv.write_condition
        output_conditionlog_header(sv)
    end

    problem = AugmentedStokesEnergyDissipationProblem()
    mesh, flow, extension, initials = setup_stokesobstacle(
        imesh,
        fixedBoundary,
        freeBoundary,
        exop,
        noSlipBoundary,
        inflowBoundary,
        inflow,
        sv
    )

    export_mesh(mesh, sv.outputPath * "mesh.msh")

    cost0 = shapefunctional(problem, mesh, flow, ap, initials)
    outer_costs::Array{Array{Float64,1},1} = [cost0]
    outer_errors::Array{Array{Float64,1},1} = [zeros(Float64, mesh.mesh.d+1)]

    # Compute relative accuracy
    accOuterLoop::Float64 = sv.epsOuterLoop
    if sv.relativeEpsOuterLoop
        accOuterLoop *= outer_costs[1][1]
    end

    # Setup total iteration count
    itrTot::Int64 = 0
    tracker = SteppingTracker()

    # Augmented Lagrangian Loop
    for k = 1:sv.maxIterationsOuterLoop
        mkpath(sv.outputPath * "Step_$k")

        if !sv.keepShape
            refresh!(mesh, flow, extension, initials)
        end

        write_flow("Step_$k/flow_0", flow, sv)
        write_quality("Step_$k/quality_0", mesh, sv)

        cost0 = shapefunctional(problem, mesh, flow, ap, initials)
        costs::Array{Array{Float64,1},1} = [cost0]
        derivatives = Array{Float64,1}()

        # Prepare accuracy (not relative, yet)
        accInnerLoop::Float64 = sv.getEpsInnerLoop(k, sv.epsInnerLoop)

        # Inner shape optimization Loop
        for i = 1:sv.maxIterationsInnerLoop
            reset!(tracker)

            compute_extension!(extension, k, i, itrTot, mesh, problem, flow, ap, initials, sv)
            exItr = itrsum(extension.iterations)

            push!(
                derivatives,
                shapederivative(problem, mesh, extension, flow, ap, initials, sv)
            )

            if i == 1
                if sv.relativeEpsInnerLoop
                    accInnerLoop *= derivatives[1]
                end

                if sv.normalize_stepsize
                    scale_stepsize!(sv, get_maxnorm(extension))
                end

                output_parameterlog(k, accInnerLoop, ap, sv)
                output_optimizationlog(k, 0, itrTot, 0, costs[1], 0.0, 0.0, tracker, mesh, initials, sv)
            end

            # Break if predicted descent sufficiently small
            if abs(derivatives[end]) < accInnerLoop
                msg = "Completed Step $k by sufficient predicted descent."
                output_information(msg, sv)
                break
            end

            sv.step!(mesh, k, i, costs, derivatives,
                problem, extension, flow, ap, initials, sv, tracker)

            if tracker.linesearchFailed
                msg = "Terminated Step $k since line search could not obtain a descent."
                output_information(msg, sv)
                break
            end
    
            update = costs[i+1][1] - costs[i][1]

            output_optimizationlog(k, i, itrTot, exItr, costs[i+1], derivatives[i], update, tracker, mesh, initials, sv)
            
            # Break if update is not numerically feasible
            if (abs(update) < sv.epsNumerics)
                msg = "Terminated Step $k as update was numerically no longer feasible."
                output_information(msg, sv)
                break
            end

            if i == sv.maxIterationsInnerLoop
                msg = "Terminated Step $k as iterations are exceeded."
                output_information(msg, sv)
            end

        end # Inner loop

        itrTot += length(costs)-1
        push!(outer_costs, costs[end])
        push!(outer_errors, compute_error(mesh,initials))

        update = outer_costs[k+1][1] - outer_costs[k][1]
        
        output_optimizationlog_loopend(k, costs[end], update, mesh, initials, sv)

        export_mesh(mesh, sv.outputPath * "Step_$k/mesh.msh")

        # Break if convergence
        if (abs(update) < accOuterLoop) && isaccurate(ap, mesh, initials)
            break
        end

        if k == sv.maxIterationsOuterLoop
            msg = "Terminating Optimization as augmented Lagrange iterations are exceeded."
            output_information(msg, sv)
        end

        # Update penalty factors and Lagrange parameters
        update!(ap, mesh, initials)
    end

    end

    output_optimizationlog_statistics(outer_costs, outer_errors, totalTime, ap, sv)
    output_information_completion(sv)
    
    return nothing
end

"""
$(TYPEDSIGNATURES)

Returns free boundary condition for the extension problem based on the shape derivative
in Hadamard form with a scalar sensitivity.
Note that the negative shape derivative is prescribed 
since the formulation for the extension problems are with respect to the negative operator. 
"""
function compute_freeboundarycondition(
    oi::Int64,
    ii::Int64,
    p::OptimizationProblem,
    om::OptimizationMesh,
    ex::ExtensionProblem,
    fs::FlowSolver,
    ap::AugmentationParameters,
    iv::InitialValues,
    sv::StaticValues
)
    gamma = shapesensitivity(p, om, ex, fs, ap, iv)

    factor = 1.0
    if sv.normalize_sensitivity
        factor = sv.sensitivityNormalizationFactor / maximum(abs.(gamma))
    end

    h = tonormal(factor * gamma, ex)
    
    write_sensitivity(gamma, h, oi, ii, ex, sv)

    return -h
end

"""
    $(TYPEDSIGNATURES)

Writes sensitivity as scalar value and mapped in normal direction
to the file specified in [StaticValues](@ref).
"""
function write_sensitivity(
    gamma::Array{Float64,1},
    h::Array{Float64,1},
    oi::Int64,
    ii::Int64,
    ex::ExtensionProblem,
    sv::StaticValues
)
    if !sv.write_sensitivity
        return
    end

    Es = assemble_basismatrix_boundary(ex.mesh, boundaryElements=ex.freeElements,
                                        qdim=1, order=ex.quadrature_order)
    Ed = assemble_basismatrix_boundary(ex.mesh, boundaryElements=ex.freeElements,
                                        qdim=ex.mesh.d, order=ex.quadrature_order)

    write_to_vtk(
        [Es' * gamma, Ed' * h],
        ex.mesh,
        ["γ", "γ⋅η"],
        sv.outputPath * "Step_$oi/sensitivity_$ii",
        [1, ex.mesh.d]
    )
end

"""
    $(TYPEDSIGNATURES)

Computes solution to the extension problem for an augmented Lagrange optimization.
"""
function compute_extension!(
    ex::ExtensionProblem,
    k::Int64,
    i::Int64,
    offset_iterations::Int64,
    om::OptimizationMesh,
    p::OptimizationProblem,
    fs::FlowSolver,
    ap::AugmentationParameters,
    iv::InitialValues,
    sv::StaticValues
)
    h = compute_freeboundarycondition(k, i, p, om, ex, fs, ap, iv, sv)

    set_condition_free!(ex, h)
    solve!(ex)

    if sv.write_condition
        output_conditionlog(k,i, offset_iterations, ex, sv)
    end
end

"""
    $(TYPEDSIGNATURES)

Sets up relevant internal objects for an augmented Lagrange optimization
based on the prescribed flow problem.
"""
function setup_stokesobstacle(
    inital_mesh::Mesh,
    fixedBoundary::Set{Boundary},
    freeBoundary::Set{Boundary},
    exop::ExtensionOperator,
    noSlipBoundary::Set{Boundary},
    inflowBoundary::Set{Boundary},
    inflow::Function,
    sv::StaticValues
)
    # Create optimization mesh
    mesh = OptimizationMesh(inital_mesh)
    
    # Compute inital flow
    flow = StokesFlowSolver(
        mesh.mesh, inflowBoundary, noSlipBoundary, inflow, verbose=false
    )
    solve!(flow)

    # Store inital values
    initials = InitialValues(mesh, flow)

    condition_tracking = sv.write_condition ? sv.outputPath * "temp_log.txt" : missing

    # Setup extension problem
    extension = ExtensionProblem(
        mesh.mesh,
        fixedBoundary,
        zeros(mesh.mesh.nnodes*mesh.mesh.d), 
        exop,
        freeBoundary = freeBoundary,
        quadrature_order = sv.quadratureOrder,
        tracking_file = condition_tracking
    )
    
    return mesh, flow, extension, initials
end
