using MinFEMShapeOpt, MinFEM, PLaplace

function test_fixednode(p::Float64)
    mesh::Mesh = import_mesh("test-bump.msh");
    noSlipBoundary = select_boundaries(mesh, 1001, 1003, 1004, 1005)
    inflowBoundary = select_boundaries(mesh, 1004)
    fixedBoundary = select_boundaries(mesh, 1001, 1002, 1003, 1004)
    freeBoundary = select_boundaries(mesh, 1005)

    box = boundingbox(mesh)
    width = box[1][2]-box[2][2]
    inflow(x) = [1-(x[2]/(width/2))^2, 0.0]

    # Prepare temporary folder
    pathBase = "temp"
    testDirPath = "" * pathBase
    while ispath(testDirPath)
        testDirPath = pathBase * "_$(rand(10000:100000))"
    end
    testDirPath *= "/"
    mkpath(testDirPath)

    statics = StaticValues(testDirPath,
        epsOuterLoop = 1e-2,
        epsInnerLoop = 1e-10,
        epsNumerics = 1e-10,
        relativeEpsInnerLoop = false,
        maxIterationsOuterLoop = 1,
        maxIterationsInnerLoop = 5,
        quadratureOrder = 3,
        write_sensitivity = true,
        stepsize = 1e-2,
        stepsizeControl = MinFEMShapeOpt.NONE,
        normalize_stepsize = true,
        verbose = false
    )

    if p > 2.0
        extOp = PLaplaceExtensionOperator(
            eps = 1e-7,
            p = p,
            stepsize = ADAPTIVE,
            harmoniclifting = false
        )
    else
        extOp = LaplaceExtensionOperator()
    end

    solve_optimization_stokes_fixednode!(
        mesh,
        fixedBoundary,
        freeBoundary,
        noSlipBoundary,
        inflowBoundary,
        inflow,
        extOp,
        Set{Int64}(),
        statics
    )

    plog = read_parameterlog(testDirPath * "parameters.txt")
    olog = read_optimizationlog(testDirPath * "log.txt")

    # Remove temporary folder
    rm(testDirPath, recursive=true, force=true)

    return true
end

@test test_fixednode(2.0)
@test test_fixednode(3.0)
