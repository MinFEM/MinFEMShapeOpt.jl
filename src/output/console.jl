"""
$(TYPEDSIGNATURES)

Prints horizontal line in width of the optimization log to the console.
"""
function print_optimizationlog_line()
    print("⧆" * repeat("=", 180) * "⧆\n")
end

"""
$(TYPEDSIGNATURES)

Prints footer for a box of the optimization log to the console.
"""
print_optimizationlog_footer() = print_optimizationlog_line()

"""
$(TYPEDSIGNATURES)

Prints header for a box of the optimization log to the console.
"""
function print_optimizationlog_header()
    print("\n\n")
    print_optimizationlog_line()

    print("‖" * cpad("Iteration",13))
    print("‖" * cpad("Lagrange Functional",46))
    print("‖" * cpad("Objective",14))
    print("‖" * cpad("Barycenter",59))
    print("‖" * cpad("Volume",44) * "‖\n")

    print("‖" * cpad("O.",2))
    print("|" * cpad("In.",4))
    print("|" * cpad("Glob.",5))
    print("‖" * cpad("Value",16))
    print("|" * cpad("Prediction",14))
    print("|" * cpad("Update",14))
    print("‖" * cpad("Value",14))
    print("‖" * cpad("Error",29))
    print("|" * cpad("Penalty",14))
    print("|" * cpad("Lagrange",14))
    print("‖" * cpad("Error",14))
    print("|" * cpad("Penalty",14))
    print("|" * cpad("Lagrange",14) * "‖\n")

    print_optimizationlog_line()
end

"""
$(TYPEDSIGNATURES)

Prints initialization of the optimization log to the console.
"""
print_optimizationlog_inital() = print_optimizationlog_header()

"""
$(TYPEDSIGNATURES)

Prints one line of the optimization log corresponding to an iteration to the console.
"""
function print_optimizationlog(
    itrOut::Int64,
    itrIn::Int64,
    itrTot::Int64,
    obj::Array{Float64,1},
    pred::Float64,
    desc::Float64,
    vol::Float64,
    bc::Vector{Float64},
    vol0::Float64,
    bc0::Vector{Float64}
)
    if (itrIn % 10) == 0 
        print_optimizationlog_footer()
        print_optimizationlog_header()
    end

    f = @sprintf("%.9e", obj[1])
    o = @sprintf("%.7e", obj[2])
    pb = @sprintf("%.7e", obj[3])
    pv = @sprintf("%.7e", obj[4])
    lb = @sprintf("%.7e", obj[5])
    lv = @sprintf("%.7e", obj[6])
    dp = @sprintf("%.7e", pred)
    d = @sprintf("%.7e", desc)
    ev = @sprintf("%.7e", vol-vol0)
    eb1 = @sprintf("%.7e", bc[1]-bc0[1])
    eb2 = @sprintf("%.7e", bc[2]-bc0[2])

    print("‖" * lpad(string(itrOut),2))
    print("|" * lpad(string(itrIn),4))
    print("|" * lpad(string(itrTot+itrIn),5))
    print("‖" * lpad(string(f),16))
    print("|" * lpad(string(dp),14))
    print("|" * lpad(string(d),14))
    print("‖" * lpad(string(o),14))
    print("‖" * lpad(string(eb1),14))
    print(" " * lpad(string(eb2),14))
    print("|" * lpad(string(pb),14))
    print("|" * lpad(string(lb),14))
    print("‖" * lpad(string(ev),14))
    print("|" * lpad(string(pv),14))
    print("|" * lpad(string(lv),14) * "‖\n")
end

"""
$(TYPEDSIGNATURES)

Prints concluding line for a loop for the optimization log to the console.
"""
function print_optimizationlog_loopend(
    itrOut::Int64,
    obj::Array{Float64,1},
    desc::Float64,
    vol::Float64,
    bc::Vector{Float64},
    vol0::Float64,
    bc0::Vector{Float64}
)
    f = @sprintf("%.9e", obj[1])
    o = @sprintf("%.7e", obj[2])
    pb = @sprintf("%.7e", obj[3])
    pv = @sprintf("%.7e", obj[4])
    lb = @sprintf("%.7e", obj[5])
    lv = @sprintf("%.7e", obj[6])
    d = @sprintf("%.7e", desc)
    ev = @sprintf("%.7e", vol-vol0)
    eb1 = @sprintf("%.7e", bc[1]-bc0[1])
    eb2 = @sprintf("%.7e", bc[2]-bc0[2])
    
    print_optimizationlog_header()

    print("‖" * lpad(string(itrOut),2))
    print("|" * repeat("/",4))
    print("|" * repeat("/",5))
    print("‖" * lpad(string(f),16))
    print("|" * repeat("/",14))
    print("|" * lpad(string(d),14))
    print("‖" * lpad(string(o),14))
    print("‖" * lpad(string(eb1),14))
    print(" " * lpad(string(eb2),14))
    print("|" * lpad(string(pb),14))
    print("|" * lpad(string(lb),14))
    print("‖" * lpad(string(ev),14))
    print("|" * lpad(string(pv),14))
    print("|" * lpad(string(lv),14) * "‖\n")
    
    print_optimizationlog_line()
end

"""
$(TYPEDSIGNATURES)

Prints a Statistics block with width of the optimization log to the console.
"""
function print_optimizationlog_statistics(
    costs::Array{Array{Float64,1},1},
    errors::Array{Array{Float64,1},1},
    time::Float64,
    augmented::Bool
)
    _time = trunc(time)
    mins = trunc(Int64, _time / 60)
    secs = @sprintf("%.02i", trunc(Int64, _time % 60))
    
    print("\n\n\n")
    print_optimizationlog_line()
    if augmented
        print("‖" * rpad(" Augmented Lagrange Optimization Converged " *
                "in $mins:$secs Minutes.",180) * "‖\n")
    else
        print("‖" * rpad(" Optimization Converged " *
                "in $mins:$secs Minutes.",180) * "‖\n")
    end
    print_optimizationlog_line()

    print_optimizationlog_header()
    
    for i = 1:length(costs)
        f = @sprintf("%.9e", costs[i][1])
        o = @sprintf("%.7e", costs[i][2])
        pb = @sprintf("%.7e", costs[i][3])
        pv = @sprintf("%.7e", costs[i][4])
        lb = @sprintf("%.7e", costs[i][5])
        lv = @sprintf("%.7e", costs[i][6])

        eb1 = @sprintf("%.7e", errors[i][1])
        eb2 = @sprintf("%.7e", errors[i][2])
        ev = @sprintf("%.7e", errors[i][3])

        print("‖" * lpad(string(i-1),2))
        print("|" * repeat("/",4))
        print("|" * repeat("/",5))
        print("‖" * lpad(string(f),16))
        print("|" * repeat("/",14))

        if i == 1
            print("|" * repeat(" ",14))
        else
            u = @sprintf("%.7e", costs[i][1] - costs[i-1][1])
            print("|" * lpad(string(u),14))
        end

        print("‖" * lpad(o,14))
        print("‖" * lpad(string(eb1),14))
        print(" " * lpad(string(eb2),14))
        print("|" * lpad(string(pb),14))
        print("|" * lpad(string(lb),14))
        print("‖" * lpad(string(ev),14))
        print("|" * lpad(string(pv),14))
        print("|" * lpad(string(lv),14) * "‖\n")
    end

    print_optimizationlog_line()

    imprLagrange = @sprintf("%.4f",(costs[end][1] / costs[1][1]- 1)*100)
    imprObjective = @sprintf("%.4f",(costs[end][2] / costs[1][2]  - 1)*100)
    print(
        "‖" *
        rpad(
            " Improved Lagrange functional value by " *
            imprLagrange *
            "% and objective functional value by " *
            imprObjective *
            "%.",
            180
        ) *
        "‖\n"
    ) 
    print_optimizationlog_line()
end

"""
$(TYPEDSIGNATURES)

Prints one line for a step size log within one iteration of the optimization log 
to the console if a line search stepping is used.
"""
function print_stepsizelog(
    itr::Int64,
    obj::Array{Float64,1},
    desc::Float64,
    bc::Vector{Float64},
    vol::Float64,
    ibc::Vector{Float64},
    ivol::Float64,
)
    f = @sprintf("%.9e", obj[1])
    o = @sprintf("%.7e", obj[2])
    pb = @sprintf("%.7e", obj[3])
    pv = @sprintf("%.7e", obj[4])
    lb = @sprintf("%.7e", obj[5])
    lv = @sprintf("%.7e", obj[6])
    d = @sprintf("%.7e", desc)
    ev = @sprintf("%.7e", vol-ivol)
    eb1 = @sprintf("%.7e", bc[1]-ibc[1])
    eb2 = @sprintf("%.7e", bc[2]-ibc[2])

    print("‖" * repeat("/",13))
    print("‖" * lpad(f,16))
    print("|" * repeat("/",14))
    print("|" * lpad(d,14))
    print("‖" * lpad(string(o),14))
    print("‖" * lpad(string(eb1),14))
    print(" " * lpad(string(eb2),14))
    print("|" * lpad(string(pb),14))
    print("|" * lpad(string(lb),14))
    print("‖" * lpad(string(ev),14))
    print("|" * lpad(string(pv),14))
    print("|" * lpad(string(lv),14) * "‖\n")
end

"""
$(TYPEDSIGNATURES)

Prints a parameter block with width of the optimization log to the console.
"""
function print_parameterlog(
    k::Int64,
    eps::Float64,
    lambda_vol::Float64,
    rho_vol::Float64,
    lambda_bc::Vector{Float64},
    rho_bc::Vector{Float64}
)
    se = @sprintf("%.5e", eps)
    lv = string(lambda_vol)
    rv = string(rho_vol)
    lbc = string(lambda_bc)
    rbc = string(rho_bc)
    
    print("\n\n")
    print_optimizationlog_line()
    print("‖" * cpad(" Augmented Lagrange Cycle $k Parameters",180) * "‖\n")
    print_optimizationlog_line()
    print("‖" * rpad(rpad("ϵ",13) * ": " * se, 180) * "‖\n")
    print("‖" * rpad(rpad("λ volume",13) * ": " * lv, 180) * "‖\n")
    print("‖" * rpad(rpad("ρ volume",13) * ": " * rv, 180) * "‖\n")
    print("‖" * rpad(rpad("λ barycenter",13) * ": " * lbc, 180) * "‖\n")
    print("‖" * rpad(rpad("ρ barycenter",13) * ": " * rbc, 180) * "‖\n")
end
