"""
$(TYPEDEF)
    
Type to hold all parameters relevant for an augmented Lagrange approach,
including a flag if the augmentation is used an optimization.
Should not be initialized directly but via wrapping constructions,
i.e., [AugmentationParameters](@ref)
or [NoAugmentationParameters](@ref) if no augmentation shall be used.    

# Fields
$(TYPEDFIELDS)
"""
mutable struct AugmentationParameters
    "Flag if augmentation is in use"
    isaugmented::Bool

    "Volume error threshold"
    tau_vol::Float64
    
    "Barycenter error threshold"
    tau_bc::Vector{Float64}
    
    "Volume lagrange multiplier"
    lambda_vol::Float64
    
    "Barycenter lagrange multiplier"
    lambda_bc::Vector{Float64}
    
    "Volume penalty factor"                            
    rho_vol::Float64
    
    "Barycenter penalty factor"
    rho_bc::Vector{Float64}
    
    "Penalty factor increment factor"
    rho_inc::Float64

    "Volume termination accuracy"
    eps_vol::Union{Missing,Float64}
    
    "Barycenter termination accuracy"
    eps_bc::Union{Missing,Vector{Float64}}
end

"""
    AugmentationParameters(;
        tau_vol::Float64 = 2e-2,
        tau_bc::Vector{Float64} = [1e-6, 1e-6],
        lambda_vol::Float64 = 0.0,
        lambda_bc::Vector{Float64}=[0.0,0.0], 
        rho_vol::Float64 = 1e2,
        rho_bc::Vector{Float64} = [1e3,1e3],
        rho_inc::Float64 = 2.0,
        eps_vol::Union{Missing,Float64} = missing,
        eps_bc::Union{Missing,Vector{Float64}} = missing
    )
    
Constructor for corresponding type if augmented Lagrange approach shall be used.    
"""
function AugmentationParameters(;
    tau_vol::Float64 = 2e-2,
    tau_bc::Vector{Float64} = [1e-6, 1e-6],
    lambda_vol::Float64 = 0.0,
    lambda_bc::Vector{Float64}=[0.0,0.0], 
    rho_vol::Float64 = 1e2,
    rho_bc::Vector{Float64} = [1e3,1e3],
    rho_inc::Float64 = 2.0,
    eps_vol::Union{Missing,Float64} = missing,
    eps_bc::Union{Missing,Vector{Float64}} = missing
)
    return AugmentationParameters(
        true,
        tau_vol,
        tau_bc,
        lambda_vol,
        lambda_bc,
        rho_vol,
        rho_bc,
        rho_inc,
        eps_vol,
        eps_bc
    )
end

"""
$(TYPEDSIGNATURES)
    
Constructor for [AugmentationParameters](@ref) no augmentation shall be used.    
"""
function NoAugmentationParameters()
    return AugmentationParameters(
        false,
        0.0,
        [0.0,0,0],
        0.0,
        [0.0,0,0],
        0.0,
        [0.0,0,0],
        0.0,
        missing,
        missing
    )
end

"""
    $(TYPEDSIGNATURES)

Update penalty factor or Lagrangian multipliers according to errors.
"""
function update!(
    ap::AugmentationParameters,
    bc::Vector{Float64},
    vol::Float64,
    ibc::Vector{Float64},
    ivol::Float64
)
    b = bc .- ibc
    for j in eachindex(b)
        if abs(b[j]) > ap.tau_bc[j]
            ap.rho_bc[j] *= ap.rho_inc
        else
            ap.lambda_bc[j] += ap.rho_bc[j] * b[j]
        end
    end

    c = vol - ivol
    if abs(c) > ap.tau_vol
        ap.rho_vol *= ap.rho_inc
    else
        ap.lambda_vol += ap.rho_vol * c
    end
end

"""
    $(TYPEDSIGNATURES)

Returns if the errors in the barycenter and the volume
computed with respect to the initial configuration are below the required accuracy.
"""
function isaccurate(
    ap::AugmentationParameters,
    bc::Vector{Float64},
    vol::Float64,
    ibc::Vector{Float64},
    ivol::Float64
)
    if !ismissing(ap.eps_bc)
        b = bc .- ibc
        if any(abs.(b) .> ap.eps_bc)
            return false
        end
    end
    
    if !ismissing(ap.eps_vol)
        c = vol - ivol
        if abs(c) > ap.eps_vol
            return false
        end
    end

    return true
end
