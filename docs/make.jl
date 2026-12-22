using Documenter, SciMLBenchmarkTools

makedocs(
    sitename = "SciMLBenchmarkTools.jl",
    modules = [SciMLBenchmarkTools],
    pages = ["Home" => "index.md"],
)
deploydocs(
    repo = "github.com/SciML/SciMLBenchmarkTools.jl.git",
    devbranch = "main",
)
