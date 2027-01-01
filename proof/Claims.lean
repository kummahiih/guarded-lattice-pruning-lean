import Lean
import LatticeFiltration
#check LatticeFiltration.NeuralVolume.volume_submod
#check LatticeFiltration.NeuralGroupFlag.group_flag
#check LatticeFiltration.NeuralRefit.guarded_orders
#check LatticeFiltration.NeuralCertified.prune
#check LatticeFiltration.NeuralTransfer.rigid
#check LatticeFiltration.NeuralTransfer.held_out
#check LatticeFiltration.NeuralCost.grouped_cholesky
#check LatticeFiltration.NeuralCost.cholesky_sixteen
#check LatticeFiltration.NeuralCost.hull_bound
#check LatticeFiltration.NeuralCost.chord_count
#check LatticeFiltration.NeuralCost.update_count
#check LatticeFiltration.NeuralCost.grouped_path_count
#check LatticeFiltration.NeuralRefit.schur
#check LatticeFiltration.NeuralRefit.all_budgets
#check LatticeFiltration.NeuralRefit.contraction
#check LatticeFiltration.NeuralWitness.gram
#check LatticeFiltration.NeuralWitness.orthogonal
#check LatticeFiltration.NeuralWitness.ordinates
#check LatticeFiltration.NeuralWitness.exterior_bound
#check LatticeFiltration.NeuralWitness.exposed
#check LatticeFiltration.NeuralWitness.scores
#check LatticeFiltration.NeuralWitness.pair
#check LatticeFiltration.NeuralWitness.paths
#check LatticeFiltration.NeuralReach.crossing
#check LatticeFiltration.NeuralReach.reachable_iff
#check LatticeFiltration.NeuralReach.optimal
#check LatticeFiltration.NeuralReach.dominates_splice
#check LatticeFiltration.NeuralCertified.pruneBest
#check LatticeFiltration.NeuralReach.Example.data
#check LatticeFiltration.NeuralReach.Example.strict
#check LatticeFiltration.NeuralScan.mask_traversal
#check LatticeFiltration.NeuralScan.bucket_total
#check LatticeFiltration.NeuralScan.point_counts
#check LatticeFiltration.NeuralScan.score_count
#check LatticeFiltration.NeuralScan.scan_count
#check LatticeFiltration.NeuralScan.scan_bounds
#check LatticeFiltration.NeuralScan.insertion_order
#check LatticeFiltration.NeuralScan.cut_bound
#check LatticeFiltration.NeuralScan.export_count
#check LatticeFiltration.NeuralScan.exports_bounds
#check LatticeFiltration.NeuralScan.exports_all
#check LatticeFiltration.NeuralScan.full_bounds
#check LatticeFiltration.NeuralScan.reach_bounds

open Lean in
run_cmd do
  let env ← getEnv
  let claims : List Name := [
    `LatticeFiltration.NeuralVolume.volume_submod,
    `LatticeFiltration.NeuralGroupFlag.group_flag,
    `LatticeFiltration.NeuralRefit.guarded_orders,
    `LatticeFiltration.NeuralCertified.prune,
    `LatticeFiltration.NeuralTransfer.rigid,
    `LatticeFiltration.NeuralTransfer.held_out,
    `LatticeFiltration.NeuralCost.grouped_cholesky,
    `LatticeFiltration.NeuralCost.cholesky_sixteen,
    `LatticeFiltration.NeuralCost.hull_bound,
    `LatticeFiltration.NeuralCost.chord_count,
    `LatticeFiltration.NeuralCost.update_count,
    `LatticeFiltration.NeuralCost.grouped_path_count,
    `LatticeFiltration.NeuralRefit.schur,
    `LatticeFiltration.NeuralRefit.all_budgets,
    `LatticeFiltration.NeuralRefit.contraction,
    `LatticeFiltration.NeuralWitness.gram,
    `LatticeFiltration.NeuralWitness.orthogonal,
    `LatticeFiltration.NeuralWitness.ordinates,
    `LatticeFiltration.NeuralWitness.exterior_bound,
    `LatticeFiltration.NeuralWitness.exposed,
    `LatticeFiltration.NeuralWitness.scores,
    `LatticeFiltration.NeuralWitness.pair,
    `LatticeFiltration.NeuralWitness.paths,
    `LatticeFiltration.NeuralReach.crossing,
    `LatticeFiltration.NeuralReach.reachable_iff,
    `LatticeFiltration.NeuralReach.optimal,
    `LatticeFiltration.NeuralReach.dominates_splice,
    `LatticeFiltration.NeuralCertified.pruneBest,
    `LatticeFiltration.NeuralReach.Example.data,
    `LatticeFiltration.NeuralReach.Example.strict,
    `LatticeFiltration.NeuralScan.mask_traversal,
    `LatticeFiltration.NeuralScan.bucket_total,
    `LatticeFiltration.NeuralScan.point_counts,
    `LatticeFiltration.NeuralScan.score_count,
    `LatticeFiltration.NeuralScan.scan_count,
    `LatticeFiltration.NeuralScan.scan_bounds,
    `LatticeFiltration.NeuralScan.insertion_order,
    `LatticeFiltration.NeuralScan.cut_bound,
    `LatticeFiltration.NeuralScan.export_count,
    `LatticeFiltration.NeuralScan.exports_bounds,
    `LatticeFiltration.NeuralScan.exports_all,
    `LatticeFiltration.NeuralScan.full_bounds,
    `LatticeFiltration.NeuralScan.reach_bounds]
  for decl in claims do
    let some info := env.find? decl | throwError "absent declaration {decl}"
    unless info.isTheorem do throwError "expected theorem {decl}"
    let some idx := env.getModuleIdxFor? decl | throwError "uncompiled theorem {decl}"
    let mod := env.header.moduleNames[idx.toNat]!
    unless mod.toString.startsWith "LatticeFiltration.Neural" do
      throwError "unexpected module {mod}"
  logInfo m!"Found {claims.length} mapped theorems in the compiled library."
