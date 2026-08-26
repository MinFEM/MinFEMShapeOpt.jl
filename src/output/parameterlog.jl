"""
$(TYPEDEF)
    
Type for collection of parameter information of an optimization run.
Should not be constructed directly, but via reading of a given output file
via [read_parameterlog](@ref).

# Fields
$(TYPEDFIELDS)
"""
mutable struct ParameterLogData
    "accuracy of outer optimization loop"
    epsOuterLoop::Float64
    "accuracy of inner optimization loop"
    epsInnerLoop::Float64
    "accuracy of numerics with respect to update"
    epsNumerics::Float64
    "flag if accuracy of outer loop is relative to initial objective"
    relativeEpsOuterLoop::Bool
    "flag if accuracy of inner loop is relative to initial objective"
    relativeEpsInnerLoop::Bool
    "flag if accuracy update during inner loop is custom"
    customEpsInnerLoop::Bool
    "maximum number of iterations of outer optimization loop"
    maxIterationsOuterLoop::Int64
    "maximum number of iterations of inner optimization loop"
    maxIterationsInnerLoop::Int64
    "flag if shape is kept throughout outer iteration"
    keepShape::Bool
    
    "default step width for stepsize control"
    stepsizeDefault::Float64
    "flag if stepsize is normalized with respect to first deformation gradient"
    stepsizeNormalized::Union{Missing,Bool}
    "type of stepsize control"
    stepsizeControl::String
    "maximum number of iterations of stepsize control"
    maxIterationsStepsizeControl::Int64
    "flag if mesh overlap is checked during stepsize control"
    checkoverlaps::Bool
    "beta parameter for line search or Armijo stepsize control"
    beta::Union{Missing,Float64}
    "gamma parameter for Armijo stepsize control"
    gamma::Union{Missing,Float64}
    "factor for sensitivity normalization if performed"
    sensitivityNormalization::Union{Missing,Float64}
    
    "accuracy of extension operator"
    eps::Float64
    "order p of extension operator"
    p::Union{Float64,Missing}
    "step size of p-Laplace extension solver"
    stepsize::Union{String,Missing}
    "flag if p-Laplace solver uses a harmonic lifting"
    harmoniclifting::Union{Bool,Missing}
    
    "accuracy for augmented Lagrange barycenter"
    eps_bc::Union{Missing,Array{Float64,1}}
    "accuracy for augmented Lagrange volume"
    eps_vol::Union{Missing,Float64}
    "error threshold for barycenter parameter update"
    tau_bc::Array{Float64,1}
    "error threshold for volume parameter update"
    tau_vol::Float64
    "factor for pentalty factor increase"
    rho_inc::Float64
    
    "number of shape optimization iterations"
    outerIterations::Int64
    "accuracy in terms of predicted descent"
    accuracy::Array{Float64,1}
    "Lagrange multipliers for barycenter"
    lambda_bc::Array{Array{Float64,1},1}
    "Lagrange multiplier for volume"
    lambda_vol::Array{Float64,1}
    "penalty factors for barycenter"
    rho_bc::Array{Array{Float64,1},1}
    "penalty factor for volume"
    rho_vol::Array{Float64,1}
end

"""
$(TYPEDSIGNATURES)

Writes prefix covering static parameters for the parameter log to file.
"""
function write_parameterlog_prefix_static(
    fileName::String,
    epsOuterLoop::Float64,
    epsInnerLoop::Float64,
    epsNumerics::Float64,
    relativeEpsOuterLoop::Bool,
    relativeEpsInnerLoop::Bool,
    customEpsInnerLoop::Bool,
    maxIterationsOuterLoop::Int64,
    maxIterationsInnerLoop::Int64,
    keepShape::Bool,
    quadratureOrder::Int64,
    stepsizeDefault::Float64,
    stepsizeControl::String,
    stepsizeNormalized::Union{Missing,Bool},
    maxIterationsStepsizeControl::Int64,
    checkoverlaps::Bool,
    beta::Union{Missing,Float64},
    gamma::Union{Missing,Float64},
    sensitivityNormalization::Union{Missing,Float64}
)
    eo = @sprintf("%.7e", epsOuterLoop)
    ei = @sprintf("%.7e", epsInnerLoop)
    en = @sprintf("%.7e", epsNumerics)
    reo = replace(@sprintf("%-5s", relativeEpsOuterLoop), " " => "~")
    rei = replace(@sprintf("%-5s", relativeEpsInnerLoop), " " => "~")
    cei = ismissing(customEpsInnerLoop) ?
        repeat("/", 5) : replace(@sprintf("%-5s", customEpsInnerLoop), " " => "~")
    mio = @sprintf("%.03i", maxIterationsOuterLoop)
    mii = @sprintf("%.05i", maxIterationsInnerLoop)
    ks = replace(@sprintf("%-5s", keepShape), " " => "~")
    qo = @sprintf("%.01i", quadratureOrder)

    sc = replace(@sprintf("%-11s", stepsizeControl), " " => "~")
    sd = @sprintf("%.7e", stepsizeDefault)
    sn = ismissing(stepsizeNormalized) ?
        repeat("/", 5) : replace(@sprintf("%-5s", stepsizeNormalized), " " => "~")
    mic = @sprintf("%.02i", maxIterationsStepsizeControl)
    ov = replace(@sprintf("%-5s", checkoverlaps), " " => "~")
    ba = ismissing(beta) ? repeat("/", 5) : @sprintf("%.03f", beta)
    ga = ismissing(gamma) ? repeat("/", 5) : @sprintf("%.03f", gamma)
    gn = ismissing(sensitivityNormalization) ?
        repeat("/", 11) : @sprintf("%.5e", sensitivityNormalization)

    open(fileName * ".txt", "a") do file
        write(file, "\$Optimization", "\n")
        write(file, rpad("Outer Loop:",29), "|")
        write(file, rpad("Inner Loop:",25), "|")
        write(file, rpad("Numerics:",14), "\n")

        write(file, rpad("ϵ",13), "|")
        write(file, rpad("rel.",5), "|")
        write(file, rpad("#",3), "|")
        write(file, rpad("keep",5), "|")
        write(file, rpad("ϵ",13), "|")
        write(file, rpad("rel.",5), "|")
        write(file, rpad("cust.",5), "|")
        write(file, rpad("#",5), "|")
        write(file, rpad("ϵ",13), "\n")
        write(file, repeat("-", 75), "\n")

        write(file, eo, " ")
        write(file, reo, " ")
        write(file, mio, " ")
        write(file, ks, " ")
        write(file, ei, " ")
        write(file, rei, " ")
        write(file, cei, " ")
        write(file, mii, " ")
        write(file, en, "\n")

        write(file, "\$Stepsize Control", "\n")
        write(file, rpad("type",11), "|")
        write(file, rpad("t0",13), "|")
        write(file, rpad("norm.",5), "|")
        write(file, rpad("#",2), "|")
        write(file, rpad("ovl.",5), "|")
        write(file, rpad("β",5), "|")
        write(file, rpad("γ",5), "|")
        write(file, rpad("sen. norm.",11), "\n")
        write(file, repeat("-", 64), "\n")

        write(file, sc, " ")
        write(file, sd, " ")
        write(file, sn, " ")
        write(file, mic, " ")
        write(file, ov, " ")
        write(file, ba, " ")
        write(file, ga, " ")
        write(file, gn, "\n")
    end
end

"""
$(TYPEDSIGNATURES)

Writes prefix covering extension parameters for the parameter log to file.
"""
function write_parameterlog_prefix_extension(
    fileName::String,
    eps::Float64,
    p::Union{Float64,Missing},
    stepsize::Union{Stepsize,Missing},
    lifting::Union{Bool,Missing},
)
    ee = @sprintf("%.7e", eps)
    pe = ismissing(p) ? 
        repeat("/", 7) : replace(rpad(@sprintf("%.05f",p),7), " " => "~")
    st = ismissing(stepsize) ? 
        repeat("/", 8) : replace(@sprintf("%-8s", stepsize), " " => "~")
    li = ismissing(lifting) ?
        repeat("/", 5) : replace(@sprintf("%-5s", lifting), " " => "~")

    open(fileName * ".txt", "a") do file
        write(file, "\$Extension", "\n")
        write(file, rpad("ϵ",13), "|")
        write(file, rpad("p",7), "|")
        write(file, rpad("step",8), "|")
        write(file, rpad("lift.",5), "\n")
        write(file, repeat("-", 36), "\n")

        write(file, ee, " ")
        write(file, pe, " ")
        write(file, st, " ")
        write(file, li, "\n")
    end
end

"""
$(TYPEDSIGNATURES)

Writes prefix covering augmentation parameters for the parameter log to file.
"""
function write_parameterlog_prefix_augmentation(
    fileName::String,
    eps_bc::Union{Missing,Vector{Float64}},
    eps_vol::Union{Missing,Float64},
    tau_bc::Vector{Float64},
    tau_vol::Float64,
    rho_inc::Float64
)
    eb1 = ismissing(eps_bc) ? repeat("/", 13) : @sprintf("%.7e", eps_bc[1])
    eb2 = ismissing(eps_bc) ? repeat("/", 13) : @sprintf("%.7e", eps_bc[2])
    ev = ismissing(eps_vol) ? repeat("/", 13) : @sprintf("%.7e", eps_vol)
    tb1 = @sprintf("%.7e", tau_bc[1])
    tb2 = @sprintf("%.7e", tau_bc[2])
    tv = @sprintf("%.7e", tau_vol)
    ri = @sprintf("%.03f", rho_inc)

    open(fileName * ".txt", "a") do file
        write(file, "\$Augmentation", "\n")
        write(file, rpad("ϵ barycenter",27), "|")
        write(file, rpad("ϵ volume",13), "|")
        write(file, rpad("τ barycenter",27), "|")
        write(file, rpad("τ volume",13), "|")
        write(file, rpad("ρ*",5), "\n")
        write(file, repeat("-", 89), "\n")

        write(file, eb1, " ")
        write(file, eb2, " ")
        write(file, ev, " ")
        write(file, tb1, " ")
        write(file, tb2, " ")
        write(file, tv, " ")
        write(file, ri, "\n")
    end
end

"""
$(TYPEDSIGNATURES)

Writes header for the parameter log to file.
"""
function write_parameterlog_header(fileName::String)
    open(fileName * ".txt", "a") do file
        write(file, "\$Iterations", "\n")
        write(file, rpad("O.",2), "|")
        write(file, rpad("ϵ",13), "|")
        write(file, rpad("λ bc",29), "|")
        write(file, rpad("λ vol",14), "|")
        write(file, rpad("ρ bc",29), "|")
        write(file, rpad("ρ vol",14), "\n")
        write(file,repeat("-",106), "\n")
    end
end

"""
$(TYPEDSIGNATURES)

Writes one entry of parameter log for the given outer iteration to file.
"""
function write_parameterlog(
    fileName::String,
    iteration::Int64,
    eps::Float64,
    lambda_bc::Vector{Float64},
    lambda_vol::Float64,
    rho_bc::Vector{Float64},
    rho_vol::Float64
)
    i = @sprintf("%.02i", iteration)
    se = @sprintf("%.7e", eps)
    lv = @sprintf("%+.7e", lambda_vol)
    lb1 = @sprintf("%+.7e", lambda_bc[1])
    lb2 = @sprintf("%+.7e", lambda_bc[2])
    rv = @sprintf("%+.7e", rho_vol)
    rb1 = @sprintf("%+.7e", rho_bc[1])
    rb2 = @sprintf("%+.7e", rho_bc[2])

    open(fileName * ".txt", "a") do file
        write(file, i, " ")
        write(file, se, " ")
        write(file, lb1, " ")
        write(file, lb2, " ")
        write(file, lv, " ")
        write(file, rb1, " ")
        write(file, rb2, " ")
        write(file, rv, "\n")
    end
end

"""
$(TYPEDSIGNATURES)

Reads a parameter file created during an optimization run
and provides them for processing as [ParameterLogData](@ref).
"""
function read_parameterlog(fileName::String)::ParameterLogData
    f = open(fileName)
    
    while (!eof(f) && (l = readline(f)) != "\$Optimization")
    end
    for i = 1:3
        readline(f) # skip human readable header lines
    end
    l = readline(f)
    a = split(l, " ")
    eps_outer_loop = parse(Float64, a[1])
    relative_eps_outer_loop = parse(Bool, replace(a[2],"~"=>""))
    max_iterations_outer_loop = parse(Int64, a[3])
    keep_shape = parse(Bool, replace(a[4],"~"=>""))
    eps_inner_loop = parse(Float64, a[5])
    relative_eps_inner_loop = parse(Bool, replace(a[6],"~"=>""))
    custom_eps_inner_loop = parse(Bool, replace(a[7],"~"=>""))
    max_iterations_inner_loop = parse(Int64, a[8])
    eps_numerics = parse(Float64, a[9])

    while (!eof(f) && (l = readline(f)) != "\$Stepsize Control")
    end
    for i = 1:2
        readline(f) # skip human readable header lines
    end
    l = readline(f)
    a = split(l, " ")
    stepsize_control = replace(a[1],"~"=>"")
    stepsize_default = parse(Float64, a[2])
    stepsize_normalized = isempty(replace(a[3],"/"=>"")) ? missing : parse(Bool, replace(a[3],"~"=>""))
    stepsize_max_iterations = parse(Int64, a[4])
    stepsize_checkoverlaps = parse(Bool, replace(a[5],"~"=>""))
    stepsize_beta = isempty(replace(a[6],"/"=>"")) ? missing : parse(Float64, a[6])
    stepsize_gamma = isempty(replace(a[7],"/"=>"")) ? missing : parse(Float64, a[7])
    sensitivity_normalization = isempty(replace(a[8],"/"=>"")) ? missing : parse(Float64, a[8])

    while (!eof(f) && (l = readline(f)) != "\$Extension")
    end
    for i = 1:2
        readline(f) # skip human readable header lines
    end
    l = readline(f)
    a = split(l, " ")
    extension_eps = parse(Float64, a[1])
    extension_p = isempty(replace(a[2],"/"=>"")) ? missing : parse(Float64, replace(a[2],"~"=>""))
    extension_stepsize = isempty(replace(a[3],"/"=>"")) ? missing : replace(a[3],"~"=>"")
    extension_lifting = isempty(replace(a[4],"/"=>"")) ? missing : parse(Bool, replace(a[4],"~"=>""))

    while (!eof(f) && (l = readline(f)) != "\$Augmentation")
    end
    for i = 1:2
        readline(f) # skip human readable header lines
    end
    l = readline(f)
    a = split(l, " ")
    eps_bc = isempty(replace(a[1],"/"=>"")) ? missing : parse.(Float64, a[1:2])
    eps_vol = isempty(replace(a[3],"/"=>"")) ? missing : parse(Float64, a[3])
    tau_bc = parse.(Float64, a[4:5])
    tau_vol = parse(Float64, a[6])
    rho_inc = parse(Float64, a[7])

    accuracy = Array{Float64,1}()
    lambda_bc = Array{Array{Float64,1},1}()
    lambda_vol = Array{Float64,1}()
    rho_bc = Array{Array{Float64,1},1}()
    rho_vol = Array{Float64,1}()

    while (!eof(f) && (l = readline(f)) != "\$Iterations")
    end
    for i = 1:2
        readline(f) # skip human readable header lines
    end
    while (!eof(f))
        l = readline(f)
        a = split(l, " ")

        push!(accuracy, parse(Float64, a[2]))
        push!(lambda_bc, parse.(Float64, a[3:4]))
        push!(lambda_vol, parse(Float64, a[5]))
        push!(rho_bc, parse.(Float64, a[6:7]))
        push!(rho_vol, parse(Float64, a[8]))
    end

    close(f)

    return ParameterLogData(
        eps_outer_loop,
        eps_inner_loop,
        eps_numerics,
        relative_eps_outer_loop,
        relative_eps_inner_loop,
        custom_eps_inner_loop,
        max_iterations_outer_loop,
        max_iterations_inner_loop,
        keep_shape,
        stepsize_default,
        stepsize_normalized,
        stepsize_control,
        stepsize_max_iterations,
        stepsize_checkoverlaps,
        stepsize_beta,
        stepsize_gamma,
        sensitivity_normalization,
        extension_eps,
        extension_p,
        extension_stepsize,
        extension_lifting,
        eps_bc,
        eps_vol,
        tau_bc,
        tau_vol,
        rho_inc,
        length(rho_vol),
        accuracy,
        lambda_bc,
        lambda_vol,
        rho_bc,
        rho_vol
    )
end
