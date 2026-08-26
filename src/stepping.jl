"""
$(TYPEDSIGNATURES)

Performs on optimization step by updating the shape
based on a given extension solution and a given step size.
Note that no check on overlapping elements or similar is performed.
"""
function step_regular!(
    om::OptimizationMesh,
    oi::Int64,
    ii::Int64,
    costs::Array{Array{Float64,1},1},
    derivatives::Array{Float64,1},
    p::OptimizationProblem,
    ex::ExtensionProblem,
    fs::FlowSolver,
    ap::AugmentationParameters,
    iv::InitialValues,
    sv::StaticValues,
    tr::SteppingTracker
)
    t = sv.stepsize

    deform_mesh!(om, ex.v, t=t)
    invalidate!(fs)
    solve!(fs)
    
    cost = shapefunctional(p, om, fs, ap, iv)
    update = cost[1] - costs[end][1]
    
    write_deformation("Step_$oi/deformation_$ii", t, ex, sv)
    invalidate!(ex)

    write_nodes("Step_$oi/nodes_$ii", om, sv)
    
    write_flow("Step_$oi/flow_$ii", fs, sv)
    write_quality("Step_$oi/quality_$ii", om, sv)

    push!(costs, cost)
    tr.iterations = 1
end

"""
$(TYPEDSIGNATURES)

Performs on optimization step by updating the shape
based on a given extension solution and a given step size.
A line search is performed to ensure the update yields a descent in the relevant objective.
Moreover, if the optimization is configured accordingly,
the update is prevented from creating overlapping elements at the boundary. 
"""
function step_linesearch!(
    om::OptimizationMesh,
    oi::Int64,
    ii::Int64,
    costs::Array{Array{Float64,1},1},
    derivatives::Array{Float64,1},
    p::OptimizationProblem,
    ex::ExtensionProblem,
    fs::FlowSolver,
    ap::AugmentationParameters,
    iv::InitialValues,
    sv::StaticValues,
    tr::SteppingTracker
)
    t = sv.stepsize
    prev_cost = costs[end][1]
    cost = Inf
    
    mesh = deepcopy(om)
    flow = deepcopy(fs)

    for j = 1:sv.maxIterationsStepsizeControl
        update_mesh!(mesh, om)
        deform_mesh!(mesh, ex.v, t=t)
        set_mesh!(flow, mesh)
        solve!(flow)

        cost = shapefunctional(p, mesh, flow, ap, iv)

        update = cost[1] - prev_cost
        
        if update < 0 && (sv.checkoverlaps ? !meshfeaturehasoverlaps(mesh,ex) : true)
            tr.iterations = j
            break
        elseif j == sv.maxIterationsStepsizeControl
            tr.iterations = j
            tr.linesearchFailed = true
        else
            t *= sv.parameters_armijo.beta
        end

        output_stepsizelog(j, cost, update, mesh, iv, sv)
    end

    if !(tr.linesearchFailed)
        write_deformation("Step_$oi/deformation_$ii", t, ex, sv)
    
        deform_mesh!(om, mesh)
        write_nodes("Step_$oi/nodes_$ii", om, sv)
        set_mesh!(fs, om.mesh)
        set_mesh!(ex, om.mesh)
        copy_result!(fs, flow)
        write_flow("Step_$oi/flow_$ii", fs, sv)
        write_quality("Step_$oi/quality_$ii", om, sv)
        invalidate!(ex)

        push!(costs, cost)
    end
end

"""
$(TYPEDSIGNATURES)

Performs on optimization step by updating the shape
based on a given extension solution and a given step size.
A line search is performed to ensure the update fulfills an Armijo condition in the relevant objective.
Moreover, if the optimization is configured accordingly,
the update is prevented from creating overlapping elements at the boundary. 
"""
function step_armijo!(
    om::OptimizationMesh,
    oi::Int64,
    ii::Int64,
    costs::Array{Array{Float64,1},1},
    derivatives::Array{Float64,1},
    p::OptimizationProblem,
    ex::ExtensionProblem,
    fs::FlowSolver,
    ap::AugmentationParameters,
    iv::InitialValues,
    sv::StaticValues,
    tr::SteppingTracker
)
    t = sv.stepsize    
    prev_cost = costs[end][1]
    pred_desc = derivatives[end]
    cost = Inf
    
    mesh = deepcopy(om)
    flow = deepcopy(fs)

    for j = 1:sv.maxIterationsStepsizeControl
        update_mesh!(mesh, om)
        deform_mesh!(mesh, ex.v, t=t)
        set_mesh!(flow, mesh)
        solve!(flow)

        cost = shapefunctional(p, mesh, flow, ap, iv)

        update = cost[1] - prev_cost
        
        if (update < sv.parameters_armijo.gamma * t * pred_desc) &&
            (sv.checkoverlaps ? !meshfeaturehasoverlaps(mesh,ex) : true)

            tr.iterations = j
            break
        elseif j == sv.maxIterationsStepsizeControl
            tr.iterations = j
            tr.linesearchFailed = true
        else
            t *= sv.parameters_armijo.beta
        end

        output_stepsizelog(j, cost, update, mesh, iv, sv)
    end

    if !(tr.linesearchFailed)
        write_deformation("Step_$oi/deformation_$ii", t, ex, sv)

        deform_mesh!(om, mesh)
        write_nodes("Step_$oi/nodes_$ii", om, sv)
        set_mesh!(fs, om.mesh)
        set_mesh!(ex, om.mesh)
        copy_result!(fs, flow)
        write_flow("Step_$oi/flow_$ii", fs, sv)
        write_quality("Step_$oi/quality_$ii", om, sv)

        invalidate!(ex)

        push!(costs, cost)
    end

end
