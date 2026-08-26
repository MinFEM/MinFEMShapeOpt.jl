"""
$(TYPEDSIGNATURES)
    
Dummy function for doing nothing, e.g. not printing to console.
"""
function donothing(args...) end

"""
$(TYPEDSIGNATURES)
    
Fix for copying of `Missing` type,
    which is required for copy operations of structs involving this type.
"""
function Base.copy(x::Missing)
    return missing
end

"""
$(TYPEDSIGNATURES)
    
Opens and closes file in write mode to clear it.
"""
function clear_file(file_name::String)
    f = open(file_name * ".txt", "w")
    close(f)
end

"""
$(TYPEDSIGNATURES)

Reimplemtation of deprecated function cpad based on current implementation of lpad and rpad.
"""
cpad(s, n::Integer, p::Union{AbstractChar,AbstractString}=' ') = cpad(string(s)::AbstractString, n, string(p))

function cpad(
    s::Union{AbstractChar,AbstractString},
    n::Integer,
    p::Union{AbstractChar,AbstractString}=' ',
) :: String
    n = Int(n)::Int
    m = signed(n) - Int(textwidth(s))::Int
    m ≤ 0 && return string(s)
    
    l = textwidth(p)
    q, r = divrem(m, l)

    t, v = divrem(q, 2)
    lp = p^(trunc(Int, t))
    rp = p^(trunc(Int, t)+v)

    r == 0 ? string(lp, s, rp) : string(lp, s, rp, first(p, r))
end
