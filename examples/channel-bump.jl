using MinFEMShapeOpt
using MinFEM, PLaplace
using Printf

function testcase_bump(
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
    mesh::Mesh = import_mesh("meshes/channel-bump.msh");
    noSlipBoundary = select_boundaries(mesh, 1001, 1002, 1003, 1005)
    inflowBoundary = select_boundaries(mesh, 1006)
    fixedBoundary = select_boundaries(mesh, 1001, 1003, 1004, 1005, 1006)
    freeBoundary = select_boundaries(mesh, 1002)

    # Setup inflow (parabola)
    box = boundingbox(mesh)
    width = box[1][2]-box[2][2]
    inflow(x) = [1-(x[2]/(width/2))^2, 0.0]

    statics = StaticValues(output_path * "bump_p$(sp)/",
        epsOuterLoop = 1e-4,
        epsInnerLoop = 1e-12,
        epsNumerics = 18.612 * 1e-5,
        maxIterationsOuterLoop = 1,
        maxIterationsInnerLoop = 5000,
        quadratureOrder = 3,
        write_sensitivity = true,
        stepsize = 1e-2,
        stepsizeControl = MinFEMShapeOpt.NONE,
        normalize_stepsize = true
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
end

testcase_bump(2.0, nonlinear=false)
# testcase_bump(3.0)
# testcase_bump(4.0)
# testcase_bump(5.0)
