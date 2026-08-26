using Documenter, MinFEMShapeOpt

Home = "Home" => "index.md"

Library = "Library" => [
    "Public" => "lib/public.md",
    "Internal" => "lib/internal.md"
]

License = "license.md"

PAGES = [
    Home,
    Library,
    License
]

FORMAT = Documenter.HTML(
    prettyurls = true,
    assets = ["assets/favicon.ico"]
)

makedocs(
    modules = [MinFEMShapeOpt],
    sitename = "MinFEMShapeOpt.jl",
    authors = "Henrik Wyschka",
    format = FORMAT,
    pages = PAGES,
    remotes = nothing
)

#deploydocs(
#    repo = "github.com/MinFEM/MinFEMShapeOpt.jl.git"
#)
