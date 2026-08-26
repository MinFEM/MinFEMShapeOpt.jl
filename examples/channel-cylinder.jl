using MinFEMShapeOpt
using MinFEM, PLaplace
using Printf

function testcase_cylinder(
    p::Float64;
    nonlinear::Bool = true
)
    sp = replace(@sprintf("%.1f",p),"."=>"")

    if sp == "20" && !nonlinear
        sp *= "lin"
    end

    output_path::String = "results/"
    mkpath(output_path)

    # Setup domain
    mesh::Mesh = import_mesh("meshes/channel-cylinder.msh");
    noSlipBoundary = select_boundaries(mesh, 1001, 1003, 1004, 1005)
    inflowBoundary = select_boundaries(mesh, 1004)
    fixedBoundary = select_boundaries(mesh, 1001, 1002, 1003, 1004)
    freeBoundary = select_boundaries(mesh, 1005)

    # Setup inflow (parabola)
    box = boundingbox(mesh)
    width = box[1][2]-box[2][2]
    inflow(x) = [1-(x[2]/(width/2))^2, 0.0]

    statics = StaticValues(output_path * "cylinder_p$(sp)/",
        epsOuterLoop = 1e-4,
        epsInnerLoop = 1e-6,
        epsNumerics = 1e-10,
        relativeEpsOuterLoop = true,
        relativeEpsInnerLoop = false,
        maxIterationsOuterLoop = 15,
        maxIterationsInnerLoop = 5000,
        quadratureOrder = 3,
        keepShape = false,
        stepsize = 1.0,
	    normalize_stepsize = false,
        stepsizeControl = MinFEMShapeOpt.ARMIJO,
        maxIterationsStepsizeControl = 32,
        parameters_armijo = ArmijoParameters(beta=0.5, gamma=0.01)
    )

    parameters = AugmentationParameters(
        tau_vol = 1e-3,
        tau_bc = [1e-4, 1e-4],
        lambda_vol = 0.0,
        lambda_bc = [0.0, 0.0],
        rho_vol = 1e4,
        rho_bc = [1e4,1e5],
        rho_inc = 1.25,
        eps_bc = 9.4232 .* [1e-5,1e-5],
        eps_vol = 7.8414 * 1e-5
    )
    
    if nonlinear
        extOp = PLaplaceExtensionOperator(
            eps = 1e-7,
            p = p,
            stepsize = ADAPTIVE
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
end

testcase_cylinder(2.0, nonlinear=false)
# testcase_cylinder(3.0)
# testcase_cylinder(4.0)
# testcase_cylinder(5.0)
