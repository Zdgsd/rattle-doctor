# Proof ledger — /home/ubuntu/rattle-src/antt/fixtures/surface/report/PathLambdaHole.antt

_Regenerated 2026-12-19T14:37Z by harness.sh. The stable state an agent re-reads every turn; the prose around it is what compaction eats._

## Verdict

```
/home/ubuntu/rattle-src/antt/fixtures/surface/report/PathLambdaHole.antt: 2 declaration(s) admitted, 0 rejected, 3 with holes (admitted by their signatures: --allow-holes); native code enabled (nat: --allow-native-ext): it answered in none of the checks by which this session admitted an item
```

## Open goals (with the facts they may use)

```
/home/ubuntu/rattle-src/antt/fixtures/surface/report/PathLambdaHole.antt:20:10: goal ?onTheLine in `p`
    i : 𝕀
    boundary i = 0 ↦ 0 | i = 1 ↦ 0
  ⊢ ℕ
  accepted for now, checked again when this hole is filled: `λ i. ?onTheLine`
/home/ubuntu/rattle-src/antt/fixtures/surface/report/PathLambdaHole.antt:23:14: goal ?underSuc in `q`
    i : 𝕀
  ⊢ ℕ
  accepted for now, checked again when this hole is filled: `λ i. suc ?underSuc`, `suc ?underSuc`
/home/ubuntu/rattle-src/antt/fixtures/surface/report/PathLambdaHole.antt:26:7: goal ?clauseBound in `r`
    i : 𝕀
    boundary i = 0 ↦ 0 | i = 1 ↦ 0
  ⊢ ℕ
/home/ubuntu/rattle-src/antt/fixtures/surface/report/PathLambdaHole.antt: 2 declaration(s) admitted, 0 rejected, 3 with holes (admitted by their signatures: --allow-holes); native code enabled (nat: --allow-native-ext): it answered in none of the checks by which this session admitted an item
```

## Next action

Fill `?onTheLine` — the goal block above lists the facts in scope. One goal per turn; re-run `harness.sh check` after filling.
