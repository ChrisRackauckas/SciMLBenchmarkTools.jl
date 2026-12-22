using SciMLTesting, SciMLBenchmarkTools, Test

run_qa(
    SciMLBenchmarkTools;
    aqua_kwargs = (;
        ambiguities = false, piracies = false, unbound_args = false, stale_deps = false,
        deps_compat = (; check_extras = false),
    ),
    explicit_imports = true,
    ei_kwargs = (;
        all_qualified_accesses_are_public = (;
            ignore = (:allowedkeywords,),
        ),
    ),
)
