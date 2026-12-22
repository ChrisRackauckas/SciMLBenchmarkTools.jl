using SciMLBenchmarkTools, SciMLTesting, Test

const TEST_GROUP = get(ENV, "GROUP", "ALL")

function activate_qa_env()
    return activate_group_env(joinpath(@__DIR__, "qa"); parent = [dirname(@__DIR__)])
end

if TEST_GROUP == "Core" || TEST_GROUP == "ALL"
    @time @testset "Core" begin
        include("core_tests.jl")
    end
end

if (TEST_GROUP == "QA" || TEST_GROUP == "ALL") && isempty(VERSION.prerelease)
    activate_qa_env()
    @time @testset "Aqua" begin
        include("qa/qa.jl")
    end
end
