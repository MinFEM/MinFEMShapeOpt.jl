"""
$(TYPEDEF)
    
Type for collection of iteration information during an optimization run,
which covers also objective values and geometric constraints.
Should not be constructed directly, but via reading of a given output file
via [read_optimizationlog](@ref).

# Fields
$(TYPEDFIELDS)
"""
mutable struct OptimizationLogData
    "total number of data lines"
    TotalLines::Int64

    "total number of iterations, not including initial lines for each outer iteration"
    TotalIterations::Int64
    "number of shape optimizations"
    OuterIterations::Int64
    "number of iterations for each shape optimization"
    InnerIterations::Array{Int64}
    "number of data line where shape optimizations start"
    InnerIterationsStart::Array{Int64}
    "outer iteration id in each iteration"
    OuterIteration::Array{Int64,1}
    "inner iteration id in each iteration"
    InnerIteration::Array{Int64,1}
    "global iteration id in each iteration"
    Iteration::Array{Int64,1}

    "iterations of the extension solver in each iteration"
    extensionIterations::Array{Int64,1}

    "iterations of the stepping scheme in each iteration"
    steppingIterations::Array{Int64,1}
    
    "Lagrange functional value in each iteration"
    Functional::Array{Float64,1}
    "Lagrange functional predicted descent in each iteration"
    PredictedDescent::Array{Float64,1}
    "Lagrange functional update value in each iteration"
    Update::Array{Float64,1}

    "Objective functional value in each iteration"
    Objective::Array{Float64,1}
    
    "barycenter in each iteration"
    Barycenter::Array{Array{Float64,1},1}
    "barycenter error in each iteration"
    ErrorBarycenter::Array{Array{Float64,1},1}
    "barycenter penalty term value in each iteration"
    PenaltyBarycenter::Array{Float64,1}
    "barycenter lagrange term value in each iteration"
    LagrangeBarycenter::Array{Float64,1}
    
    "volume in each iteration"
    Volume::Array{Float64,1}
    "volume error in each iteration"
    ErrorVolume::Array{Float64,1}
    "barycenter penalty term value in each iteration"
    PenaltyVolume::Array{Float64,1}
    "barycenter lagrange term value in each iteration"
    LagrangeVolume::Array{Float64,1}
end

"""
$(TYPEDSIGNATURES)

Writes header for the optimization log to file.
"""
function write_optimizationlog_header(fileName::String)
    # Initialize Output Log
    open(fileName * ".txt", "w") do file
        write(file, rpad("Iteration",13), "|")
        write(file, rpad("Ext.",5), "|")
        write(file, rpad("St.",3), "|")
        write(file, rpad("Lagrange Functional",56), "|")
        write(file, rpad("Objective",18), "|")
        write(file, rpad("Barycenter",101), "|")
        write(file, rpad("Volume",71), "\n")

        write(file, rpad("O.",2), "|")
        write(file, rpad("In.",4), "|")
        write(file, rpad("Glob.",5), "|")

        write(file, rpad("It.",5), "|")

        write(file, rpad("It.",3), "|")
        
        write(file, rpad("Value",18), "|")
        write(file, rpad("Pred. Desc.",18), "|")
        write(file, rpad("Update",18), "|")

        write(file, rpad("Value",18), "|")

        write(file, rpad("Coordinates",33), "|")
        write(file, rpad("Error",33), "|")
        write(file, rpad("Penalty",16), "|")
        write(file, rpad("Lagrange",16), "|")

        write(file, rpad("Value",16), "|")
        write(file, rpad("Error",16), "|")
        write(file, rpad("Penalty",16), "|")
        write(file, rpad("Lagrange",16), "\n")
        write(file, repeat("-", 269), "\n")
        write(file, "\$Iterations", "\n")
    end
end

"""
$(TYPEDSIGNATURES)

Writes one entry of optimization log for the given set of iterations to file.
"""
function write_optimizationlog(
    fileName::String,
    itrOut::Int64,
    itrIn::Int64,
    itrTot::Int64,
    exItr::Int64,
    stItr::Int64,
    obj::Array{Float64,1},
    pred_desc::Float64,
    desc::Float64,
    vol::Float64,
    bc::Vector{Float64},
    vol0::Float64,
    bc0::Vector{Float64}
)
    io = @sprintf("%.02i", itrOut)
    ii = @sprintf("%.04i", itrIn)
    ig = @sprintf("%.05i", itrTot + itrIn)
    ex = @sprintf("%.05i", exItr)
    st = @sprintf("%.03i", stItr)
    f = @sprintf("%+.11e", obj[1])
    o = @sprintf("%+.11e", obj[2])
    pb = @sprintf("%+.9e", obj[3])
    pv = @sprintf("%+.9e", obj[4])
    lb = @sprintf("%+.9e", obj[5])
    lv = @sprintf("%+.9e", obj[6])
    pd = @sprintf("%+.11e", pred_desc)
    d = @sprintf("%+.11e", desc)
    v = @sprintf("%+.9e", vol)
    ev = @sprintf("%+.9e", vol - vol0)
    b1 = @sprintf("%+.9e", bc[1])
    b2 = @sprintf("%+.9e", bc[2])
    eb1 = @sprintf("%+.9e", bc[1] - bc0[1])
    eb2 = @sprintf("%+.9e", bc[2] - bc0[2])

    open(fileName * ".txt", "a") do file
        write(file, io, " ")
        write(file, ii, " ")
        write(file, ig, " ")

        write(file, ex, " ")

        write(file, st, " ")

        write(file, f, " ")
        write(file, pd, " ")
        write(file, d, " ")

        write(file, o, " ")

        write(file, b1, " ")
        write(file, b2, " ")
        write(file, eb1, " ")
        write(file, eb2, " ")
        write(file, pb, " ")
        write(file, lb, " ")


        write(file, v, " ")
        write(file, ev, " ")
        write(file, pv, " ")
        write(file, lv, "\n")
    end
end

"""
$(TYPEDSIGNATURES)

Reads an optimization log file created during an optimization run
and provides the data for processing as [OptimizationLogData](@ref).
"""
function read_optimizationlog(fileName::String) :: OptimizationLogData   
    totalLines = 0
    open(fileName) do f
        while (!eof(f) && (l = readline(f)) != "\$Iterations")
        end

        while (!eof(f))
            l = readline(f)
            totalLines += 1
        end
    end
    
    outerIterations::Int64 = 1
    innerIterations = Array{Int64,1}(undef,totalLines)
    innerIterationsStart = Array{Int64,1}(undef,totalLines)
    innerIterationsStart[1] = 1

    iteration = Array{Int64,1}(undef,totalLines)
    innerIteration = Array{Int64,1}(undef,totalLines)
    outerIteration = Array{Int64,1}(undef,totalLines)

    extensionIterations = Array{Int64,1}(undef,totalLines)

    steppingIterations = Array{Int64,1}(undef,totalLines)

    functional = Array{Float64,1}(undef,totalLines)
    derivative = Array{Float64,1}(undef,totalLines)
    update = Array{Float64,1}(undef,totalLines)

    objective = Array{Float64,1}(undef,totalLines)

    barycenter = Array{Array{Float64,1},1}(undef,totalLines)
    error_bc = Array{Array{Float64,1},1}(undef,totalLines)
    penalty_bc = Array{Float64,1}(undef,totalLines)
    lagrange_bc = Array{Float64,1}(undef,totalLines)

    volume = Array{Float64,1}(undef,totalLines)
    error_vol = Array{Float64,1}(undef,totalLines)
    penalty_vol = Array{Float64,1}(undef,totalLines)
    lagrange_vol = Array{Float64,1}(undef,totalLines)

    f = open(fileName)

    while (!eof(f) && (l = readline(f)) != "\$Iterations")
    end

    k = 1
    while (!eof(f))
        l = readline(f)
        a = split(l, " ")

        outerIteration[k] = parse(Int64, a[1])
        innerIteration[k] = parse(Int64, a[2]) 
        iteration[k] = parse(Int64, a[3])

        extensionIterations[k] = parse(Int64, a[4])

        steppingIterations[k] = parse(Int64, a[5])

        functional[k] = parse(Float64, a[6])
        derivative[k] = parse(Float64, a[7])
        update[k] = parse(Float64, a[8])
        objective[k] = parse(Float64, a[9])

        barycenter[k] = [parse(Float64, a[10]), parse(Float64, a[11])]
        error_bc[k] = [parse(Float64, a[12]), parse(Float64, a[13])]
        penalty_bc[k] = parse(Float64, a[14])
        lagrange_bc[k] = parse(Float64, a[15])

        volume[k] = parse(Float64, a[16])
        error_vol[k] = parse(Float64, a[17])
        penalty_vol[k] = parse(Float64, a[18])
        lagrange_vol[k] = parse(Float64, a[19])

        if k > 1 && outerIteration[k] > outerIteration[k-1]
            innerIterations[outerIterations] = innerIteration[k-1]
            outerIterations += 1
            innerIterationsStart[outerIterations] = k
        end

        k += 1
    end
    innerIterations[outerIterations] = innerIteration[k-1]

    close(f)

    return OptimizationLogData(
        totalLines,
        totalLines - outerIterations,
        outerIterations,
        innerIterations[1:outerIterations],
        innerIterationsStart[1:outerIterations],
        outerIteration,
        innerIteration,
        iteration,
        extensionIterations,
        steppingIterations,
        functional,
        derivative,
        update,
        objective,
        barycenter,
        error_bc,
        penalty_bc,
        lagrange_bc,
        volume,
        error_vol,
        penalty_vol,
        lagrange_vol
    )
end

"""
$(TYPEDSIGNATURES)

Computes a-posteriori improvment in the objective and Lagrange functionals
achieved by the optimization from [OptimizationLogData](@ref)
and prints the values to the console.
"""
function compute_improvement(data::OptimizationLogData)
    imprLagrange = @sprintf("%.6f",(1 - data.Functional[1] / data.Functional[end])*100)
    imprObjective = @sprintf("%.6f",(1 - data.Objective[1] / data.Objective[end])*100)
    println("Lagrange Functional:  $(imprLagrange)%")
    println("Objective Functional: $(imprObjective)%")
end 

"""
$(TYPEDSIGNATURES)

Computes a-posteriori statistics from [OptimizationLogData](@ref)
and prints them to the console.
"""
function compute_statistics(data::OptimizationLogData)
    print("⧆" * repeat("=", 165) * "⧆\n")
    print("‖" * cpad("Iteration",13))
    print("‖" * cpad("Lagrange Functional",31))
    print("‖" * cpad("Objective",14))
    print("‖" * cpad("Barycenter",59))
    print("‖" * cpad("Volume",44) * "‖\n")

    print("‖" * cpad("O.",2))
    print("|" * cpad("In.",4))
    print("|" * cpad("Glob.",5))
    print("‖" * cpad("Value",16))
    print("|" * cpad("Update",14))
    print("‖" * cpad("Value",14))
    print("‖" * cpad("Error",29))
    print("|" * cpad("Penalty",14))
    print("|" * cpad("Lagrange",14))
    print("‖" * cpad("Error",14))
    print("|" * cpad("Penalty",14))
    print("|" * cpad("Lagrange",14) * "‖\n")
    print("⧆" * repeat("=", 165) * "⧆\n")

    entries::Array{Int64} = []
    for i in data.InnerIterationsStart
        if i == 1
            push!(entries, i)
        else
            push!(entries, i-1)
        end
    end
    push!(entries, data.TotalLines)
    
    prev_id::Int64 = -1
    iter::Int64 = 0
    for id in entries
        f = @sprintf("%.9e", data.Functional[id])
        o = @sprintf("%.7e", data.Objective[id])
        pb = @sprintf("%.7e", data.PenaltyBarycenter[id])
        pv = @sprintf("%.7e", data.PenaltyVolume[id])
        lb = @sprintf("%.7e", data.LagrangeBarycenter[id])
        lv = @sprintf("%.7e", data.LagrangeVolume[id])

        eb1 = @sprintf("%.7e", data.ErrorBarycenter[id][1])
        eb2 = @sprintf("%.7e", data.ErrorBarycenter[id][2])
        ev = @sprintf("%.7e", data.ErrorVolume[id])

        print("‖" * lpad(string(iter),2))
        print("|" * repeat("/",4))
        print("|" * repeat("/",5))
        print("‖" * lpad(string(f),16))

        if prev_id == -1
            print("|" * repeat(" ",14))
        else
            u = @sprintf("%.7e", data.Functional[id] - data.Functional[prev_id])
            print("|" * lpad(string(u),14))
        end
        prev_id  = id
        iter += 1

        print("‖" * lpad(o,14))
        print("‖" * lpad(string(eb1),14))
        print(" " * lpad(string(eb2),14))
        print("|" * lpad(string(pb),14))
        print("|" * lpad(string(lb),14))
        print("‖" * lpad(string(ev),14))
        print("|" * lpad(string(pv),14))
        print("|" * lpad(string(lv),14) * "‖\n")
    end
    print("⧆" * repeat("=", 165) * "⧆\n")
end    
