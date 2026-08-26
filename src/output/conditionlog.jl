"""
$(TYPEDEF)
    
Type for processing condition related values from extension problems
to output in corresponding log file.
Should not be initialized directly but via processing functions,
e.g., [`process_condition_plaplace`](@ref).    

# Fields
$(TYPEDFIELDS)
"""
mutable struct ExtensionConditionData
    "Minimal condition of linear systems during auxilliary path-following"
    minimal_auxilliary::Union{Missing,Float64}

    "Minimal condition of linear systems during auxilliary path-following"
    average_auxilliary::Union{Missing,Float64}

    "Minimal condition of linear systems during auxilliary path-following"
    maximal_auxilliary::Union{Missing,Float64}

    "Minimal condition of linear systems during main path-following"
    minimal_main::Union{Missing,Float64}

    "Minimal condition of linear systems during main path-following or single linear solve"
    average_main::Union{Missing,Float64}

    "Minimal condition of linear systems during main path-following"
    maximal_main::Union{Missing,Float64}
end

"""
$(TYPEDSIGNATURES)

Processes condition numbers occurring during Laplace extension by [extension_laplace!](@ref)
and returns them as [ExtensionConditionData](@ref).
"""
function process_condition_laplace(condition::Float64)
    return ExtensionConditionData(
        missing,
        missing,
        missing,
        missing,
        condition,
        missing
    )
end

"""
$(TYPEDSIGNATURES)

Processes condition numbers occurring during p-Laplace extension by [extension_plaplace!](@ref)
and returns them as [ExtensionConditionData](@ref).
"""
function process_condition_plaplace(data::AlgorithmLogData)
    x = findfirst(o -> o == "M", data.sections)
    auxconds = data.conditions[1:(x-1)]
    mainconds = data.conditions[x:end]
    return ExtensionConditionData(
        minimum(auxconds),
        mean(auxconds),
        maximum(auxconds),
        minimum(mainconds),
        mean(mainconds),
        maximum(mainconds)
    )
end

"""
$(TYPEDEF)
    
Type for collection of extension problem condition number information during an optimization run.
Should not be constructed directly, but via reading of a given output file
via [read_conditionlog](@ref).

# Fields
$(TYPEDFIELDS)
"""
mutable struct OptimizationConditionData
    "Total number of data lines"
    TotalLines::Int64

    "Total number of iterations, not including initial lines for each outer iteration"
    TotalIterations::Int64

    "Number of shape optimizations"
    OuterIterations::Int64

    "Number of iterations for each shape optimization"
    InnerIterations::Array{Int64}

    "Number of data line where shape optimizations start"
    InnerIterationsStart::Array{Int64}
    
    "Outer iteration id in each iteration"
    OuterIteration::Array{Int64,1}

    "Inner iteration id in each iteration"
    InnerIteration::Array{Int64,1}

    "Global iteration id in each iteration"
    Iteration::Array{Int64,1}

    "Minimal condition of linear systems during auxilliary path-following for each iteration"
    MinimalAuxilliaryConditions::Array{Float64,1}

    "Average condition of linear systems during auxilliary path-following for each iteration"
    AverageAuxilliaryConditions::Array{Float64,1}

    "Maximal condition of linear systems during auxilliary path-following for each iteration"
    MaximalAuxilliaryConditions::Array{Float64,1}

    "Minimal condition of linear systems during main path-following for each iteration"
    MinimalMainConditions::Array{Float64,1}

    "Average condition of linear systems during main path-following for each iteration"
    AverageMainConditions::Array{Float64,1}

    "Maximal condition of linear systems during main path-following for each iteration"
    MaximalMainConditions::Array{Float64,1}
end


"""
$(TYPEDSIGNATURES)

Wrapper for parsing condition values, which can be missing, for output.
"""
function parse_condition_value(val::Union{Missing,Float64})
    return ismissing(val) ? repeat("-", 13) : @sprintf("%.7e", val) 
end

"""
$(TYPEDSIGNATURES)

Wrapper for parsing condition values, which can be missing, for input.
"""
function parse_condition_value(val::AbstractString)
    return val == repeat("-", 13) ? NaN : parse(Float64, val) 
end

"""
$(TYPEDSIGNATURES)

Writes header for the condition log to file.
"""
function write_conditionlog_header(fileName::String)
    # Initialize Output Log
    open(fileName * ".txt", "w") do file
        write(file, rpad("O.",2), "|")
        write(file, rpad("In.",3), "|")
        write(file, rpad("Glob.",5), "|")
        write(file, rpad("Aux. min",13), "|")
        write(file, rpad("Aux. avg",13), "|")
        write(file, rpad("Aux. max",13), "|")
        write(file, rpad("Main min",13), "|")
        write(file, rpad("Main avg",13), "|")
        write(file, rpad("Main max",13), "\n")
        write(file,repeat("-", 96), "\n")
        write(file,"\$Iterations\n")
    end
end

"""
$(TYPEDSIGNATURES)

Writes one entry of condition log for the given set of iterations to file.
"""
function write_conditionlog(
    fileName::String,
    itrOut::Int64,
    itrIn::Int64,
    itrTot::Int64,
    data::ExtensionConditionData
)

    io = @sprintf("%.02i", itrOut)
    ii = @sprintf("%.03i", itrIn)
    ig = @sprintf("%.05i", itrTot + itrIn)
    mincond_aux = parse_condition_value(data.minimal_auxilliary)
    avgcond_aux = parse_condition_value(data.average_auxilliary)
    maxcond_aux = parse_condition_value(data.maximal_auxilliary)
    mincond_main = parse_condition_value(data.minimal_main)
    avgcond_main = parse_condition_value(data.average_main)
    maxcond_main = parse_condition_value(data.maximal_main)

    open(fileName * ".txt", "a") do file
        write(file, io, " ")
        write(file, ii, " ")
        write(file, ig, " ")
        write(file, mincond_aux, " ")
        write(file, avgcond_aux, " ")
        write(file, maxcond_aux, " ")
        write(file, mincond_main, " ")
        write(file, avgcond_main, " ")
        write(file, maxcond_main, "\n")
    end
end

"""
$(TYPEDSIGNATURES)

Reads a condition log file created during an optimization run
and provides them for processing as [OptimizationConditionData](@ref).
"""
function read_conditionlog(fileName::String)   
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

    aux_min = Array{Float64,1}(undef,totalLines)
    aux_avg = Array{Float64,1}(undef,totalLines)
    aux_max = Array{Float64,1}(undef,totalLines)
    main_min = Array{Float64,1}(undef,totalLines)
    main_avg = Array{Float64,1}(undef,totalLines)
    main_max = Array{Float64,1}(undef,totalLines)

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
        aux_min[k] = parse_condition_value(a[4])
        aux_avg[k] = parse_condition_value(a[5])
        aux_max[k] = parse_condition_value(a[6])
        main_min[k] = parse_condition_value(a[7])
        main_avg[k] = parse_condition_value(a[8])
        main_max[k] = parse_condition_value(a[9])

        if k > 1 && outerIteration[k] > outerIteration[k-1]
            innerIterations[outerIterations] = innerIteration[k-1]
            outerIterations += 1
            innerIterationsStart[outerIterations] = k
        end

        k += 1
    end
    innerIterations[outerIterations] = innerIteration[k-1]

    close(f)

    return OptimizationConditionData(
        totalLines,
        totalLines - outerIterations,
        outerIterations,
        innerIterations[1:outerIterations],
        innerIterationsStart[1:outerIterations],
        outerIteration,
        innerIteration,
        iteration,
        aux_min,
        aux_avg,
        aux_max,
        main_min,
        main_avg,
        main_max
    )
end
