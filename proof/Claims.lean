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
    `LatticeFiltration.NeuralRefit.contraction]
  for decl in claims do
    let some info := env.find? decl | throwError "absent declaration {decl}"
    unless info.isTheorem do throwError "expected theorem {decl}"
    let some idx := env.getModuleIdxFor? decl | throwError "uncompiled theorem {decl}"
    let mod := env.header.moduleNames[idx.toNat]!
    unless mod.toString.startsWith "LatticeFiltration.Neural" do
      throwError "unexpected module {mod}"
  logInfo m!"Found {claims.length} mapped theorems in the compiled library."
