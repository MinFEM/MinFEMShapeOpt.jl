![MinFEMShapeOpt Logo](assets/logo.png)

# MinFEMShapeOpt.jl
*A minimalistic Shape Optimization Toolbox for MinFEM.jl*

This toolbox provides a minimalistic approach to the shape optimization
of obstacles in Stokes flow using FEM. 
It is an application of the minimalistic FEM Library [MinFEM.jl](https://minfem.github.io/MinFEM.jl/stable/),
where the flow is solved by the module [MinFEMFlow.jl](https://minfem.github.io/MinFEMFlow.jl/stable/)
and p-harmonic extension problems are solved via [PLaplace.jl](https://hwyschka.github.io/PLaplace.jl/stable/).

The toolbox provides two different approaches based on the necessary geometric constraints:

* An augmented Lagrange approach, where the barycenter and the volume of the initial domain are fixed
  using Lagrange multipliers and penalty terms in an iterative procedure.

* A fixed node approach, where only a set of nodes in the geometry is fixed
  and no other geometric constraints are prescribed.

For both these approaches, the toolbox contains an example:

* Optimization of a cylindrical obstacle in the center of a two-dimensional channel flow

* Optimization of a bump on the bottom wall of a two-dimensional channel flow.

These examples can simply be executed from the `examples/` directory.
However, bring some time as in particular the first example requires a notable computational effort.
Alternatively, you can also reduce the accuracy parameters in the corresponding code files.

For more experienced users, we further offer the **Library** with a full list of types,
functions and methods provided by MinFEMShapeOpt featuring explicit documentation.

```@contents
Pages = ["lib/public.md", "lib/internal.md"]
Depth = 1
```
