using MinFEMShapeOpt, MinFEM, PLaplace

function test_augmentedlagrange(p::Float64)
    mesh::Mesh = import_mesh("test-cylinder.msh");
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
        maxIterationsOuterLoop = 2,
        maxIterationsInnerLoop = 3,
        quadratureOrder = 3,
        stepsize = 1e-1,
	    normalize_stepsize = false,
        stepsizeControl = MinFEMShapeOpt.ARMIJO,
        maxIterationsStepsizeControl = 32,
        parameters_armijo = ArmijoParameters(beta=0.5, gamma=0.01),
        checkoverlaps = false,
        verbose = false
    )

    parameters = AugmentationParameters(
        tau_vol = 1e-3,
        tau_bc = [1e-4, 1e-4],
        lambda_vol = 0.0,
        lambda_bc = [0.0, 0.0],
        rho_vol = 1e4,
        rho_bc = [1e4,1e5],
        rho_inc = 1.25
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

    solve_optimization_augmentedlagrange_stokesflow!(
        mesh,
        fixedBoundary,
        freeBoundary,
        noSlipBoundary,
        inflowBoundary,
        inflow,
        extOp,
        parameters,
        statics
    )

    plog = read_parameterlog(testDirPath * "parameters.txt")
    olog = read_optimizationlog(testDirPath * "log.txt")

    # Remove temporary folder
    rm(testDirPath, recursive=true, force=true)

    return true
end

@test test_augmentedlagrange(2.0)
@test test_augmentedlagrange(3.0)
