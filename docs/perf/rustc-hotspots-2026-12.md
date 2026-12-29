# CodSpeed rustc wave 2: ranked targets (selected 2026-12-29 ~04:45 EET)

Base: 2cb6cea27 (rustc 1.102.0-dev stage1), Jimmy (pepe-thinkpad, 32 threads). perf is unavailable (perf_event_paranoid=3), so profiles use -Zself-profile.

## Data
- Existing: official/results/baseline/runs.csv (3 reps, medians), official/results/profile (incr-leaf, 8 crates), wave 1 RESULT.md files.
- New: official/results/wave2-profile (full build, all 16 crate/mode cases, every rustc invocation in the build aggregated) and official/results/wave2-profile-incr (incr-leaf rebuild, all 16 cases, leaf crate only). Scripts: official/wave2-profile.sh, official/wave2-profile-incr.sh.
- Share = sum over the 32 benchmark cases of baseline median wall time x (query self time / total self-profile CPU time of that case), divided by total baseline wall (71.899 s). Self time excludes callees, so nested work is attributed to the callee query.

## Ranked shares of total benchmark wall time
| Rank | Area | Share | Notes |
|---|---|---:|---|
| excluded | trait solving and typeck (typeck_root 15.01%, check_well_formed 4.13%, compare_impl_item 2.10%, ...) | 27.12% | excluded by request; wave 1 trait-solver rejected |
| 1 | LLVM and codegen backend (LLVM_module_codegen_emit_obj 4.43%, LLVM_passes 2.36%, codegen_module 1.74%, ...) | 10.05% | present in check suites too, because proc-macro and build-script crates are codegenned; wave 1 codegen job tried the monomorphization collector, not LLVM |
| 2 | borrow checking (mir_borrowck 6.84% plus liveness/dataflow) | 9.21% | broad across all check suites; wave 1 borrowck job actually changed check_match (0.90%), not borrowck |
| 3 | MIR building (mir_built 2.56%, thir_body 0.68%, mir_promoted 0.34%) | 3.58% | broad across check suites |
| excluded | macro expansion and resolution (expand_crate 3.38%, late_resolve_crate 0.94%) | 4.94% | excluded by request; wave 1 macros rejected |
| 4 | metadata encoding (generate_crate_metadata) | 1.91% | mostly full builds; metadata decoding adds 0.52% |
| - | HIR lowering (lower_to_hir) | 1.56% | next candidate |
| - | match checking (check_match) | 0.90% | wave 1 attempt inconclusive |
| - | monomorphization and CGU partitioning | 0.65% | wave 1 collector attempt, no demonstrated win |

Suite-equal weighting gives the same order: LLVM/codegen 5.62% emit + 3.30% passes, mir_borrowck 6.11%, mir_built 2.26%, generate_crate_metadata 1.82%.

## Chosen targets (one job each)
1. LLVM and codegen backend, branch blitz/codspeed-w2-llvm-codegen
2. Borrow checking, branch blitz/codspeed-w2-borrowck
3. MIR building, branch blitz/codspeed-w2-mir-build
4. Metadata encoding, branch blitz/codspeed-w2-metadata
