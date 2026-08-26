"""
$(TYPEDEF)
    
Type to track iteration data throughout a stepping process,
which can then be used for conditional statements and logging
in the optimization loop.
Should not be initialized directly but via wrapping constructions,
which provides appropriate initial values.

# Fields
$(TYPEDFIELDS)
"""
mutable struct SteppingTracker
    "Flag if a line search exceed its maximum number of iterations"
    linesearchFailed::Bool

    "Updates or iterations, e.g., of line search, performed during step"
    iterations::Int64
end

"""
$(TYPEDSIGNATURES)

Constructor for corresponding type, which sets the appropriate initial values.
"""
function SteppingTracker()
    return SteppingTracker(false, 0)
end

"""
$(TYPEDSIGNATURES)

Resets the given [SteppingTracker](@ref) to the appropriate initial values
such that it can be used for a new stepping process.
"""
function reset!(tracker::SteppingTracker)
    tracker.linesearchFailed = false
    tracker.iterations = 0
end
