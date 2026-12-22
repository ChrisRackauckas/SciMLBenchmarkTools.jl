using SciMLBenchmarkTools, StructArrays, Plots, Test

ENV["GKSwstype"] = "100"

struct MockProfile <: AbstractBenchmarkProfile end

@testset "Catalog & Provider Registration" begin
    cat = default_catalog(; env = @__MODULE__)
    @test cat isa AlgorithmCatalog

    register_catalog_provider!(
        :mock_provider, _env -> [
            AlgorithmSpec(
                id = :mock_alg,
                name = "MockAlg",
                factory = (_ctx, _e) -> :mock,
                families = (:test_family,),
                provider = :mock_provider,
                domains = (:generic,),
                coverage = :core,
                extra = (; custom_flag = true),
            ),
        ],
    )
    try
        cat2 = default_catalog(; env = @__MODULE__)
        s = only(x for x in cat2.specs if x.id === :mock_alg)
        @test s.extra.custom_flag == true
        @test length(catalog_specs(cat2; domain = :generic, coverage = :core)) == 1
    finally
        unregister_catalog_provider!(:mock_provider)
    end
end

@testset "WorkPrecision, Pareto Ranking, Autoplot, and Persistence" begin
    errs1 = StructArray([(final = 1.0e-3,), (final = 1.0e-6,)])
    errs2 = StructArray([(final = 2.0e-3,), (final = 2.0e-6,)])
    wp1 = WorkPrecision(nothing, [1.0e-3, 1.0e-6], [1.0e-3, 1.0e-6], errs1, [0.01, 0.05], nothing, nothing, "A", :final, 2, [:newton, :reference])
    wp2 = WorkPrecision(nothing, [1.0e-3, 1.0e-6], [1.0e-3, 1.0e-6], errs2, [0.02, 0.08], nothing, nothing, "B", :final, 2, [:newton])
    wp_set = WorkPrecisionSet([wp1, wp2], 2, [1.0e-3, 1.0e-6], [1.0e-3, 1.0e-6], nothing, [Dict{Symbol, Any}(:alg => :A), Dict{Symbol, Any}(:alg => :B)], ["A", "B"], :final, nothing, [:final])

    @test available_errors(wp_set) == [:final]
    @test length(filter_by_tags(wp_set, :reference).wps) == 1
    @test length(exclude_by_tags(wp_set, :reference).wps) == 1
    @test !isempty(pareto_frontier(wp_set))
    @test !isempty(rank_methods(wp_set))

    lane = LaneSpec(:endpoint, wp_set.setups, [:a, :b], [1.0e-3, 1.0e-6], [1.0e-3, 1.0e-6], [:final], :final, NamedTuple(), nothing)
    ctx = BenchmarkContext(:generic, 2, false, false, false, false, false, :none, :none, false, :dense, :cpu, false, :standard, Symbol[])
    plan = BenchmarkPlan("mock", nothing, MockProfile(), ctx, [lane], CandidateDisposition[], CandidateDisposition[], PlotPlan(PlotSpec[]), (; numruns = 2), "fp-mock")
    rep = BenchmarkReport(plan, Dict(:endpoint => wp_set), [:endpoint], BenchmarkFailure[], CandidateDisposition[], Dict{Symbol, Any}(), "fp-mock")
    @test !isempty(pareto_summary(rep))
    tbl = report_table(rep)
    @test length(tbl.algorithm_id) == 4
    mktempdir() do dir
        path = joinpath(dir, "report.jls")
        save_report(path, rep)
        loaded = load_report(path)
        @test loaded.fingerprint == "fp-mock"
        @test loaded.lane_order == [:endpoint]
    end

    ap = autoplot(wp_set; families = [:newton], reference_tags = [:reference])
    @test haskey(ap, "family_newton")
    @test haskey(ap, "best_of_families")
    @test haskey(ap, "all")
    @test plot(wp_set) !== nothing

    @test occursin("without executing any solves", string(@doc SciMLBenchmarkTools.benchmark_plan))
end
