using MinFEMShapeOpt
using Test

tests = ["test_augmentedlagrange", "test_fixednode"]

for t in tests
    include("$(t).jl")
end
