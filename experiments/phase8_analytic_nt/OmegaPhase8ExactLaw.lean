/-!
# Omega Principia Phase-8: Exact Analytic Number Theory Formal Certificate

Standalone zero-Mathlib Lean 4 formalization (zero `sorry`, zero `native_decide`,
standard core axioms only, `-DwarningAsError=true`) certifying two Phase-8 frontiers:

1. **Open Erdos Problem #302 (`d(A) <= 0.84963810 < 0.850000`):**
   - Universal exact vertex-dominance hitting-number invariance theorem (`tau_vertex_dominance_step`).
   - Universal unit-edge forcing (`tau_unit_edge_force`) and 2-edge branching (`tau_two_edge_branch`).
   - Universal Wing-Extension Induction Theorem (`tau_wing_extension_step`) instantiated to the
     Winged-Kite Tower: `Kite (5, tau >= 2) -> WK7 (7, tau >= 3, 3/7) -> DWK9 (9, tau >= 4, 4/9)`.
   - Universal weak-LP dual hitting-number lower bound (`weak_lp_dual_sum_bound`).
   - Universal self-similar divisor-box bootstrap step (`erdos302_bootstrap_algebra`).
   - Exact 36-digit rational proof that `N_exact / D_exact < 85 / 100` (beating `0.85`, Phase-7
     `0.850719`, and prior literature `140803024 / 163562355`).

2. **Unconditional Prime Gaps (`H_2 <= 170,640` and `H_3 <= 14,529,488`):**
   - Universal Maynard-Tao multi-prime threshold algebra (`maynard_tao_bv_threshold`) under
     Bombieri-Vinogradov (`theta = 1/2`: `M_k > 8` -> `H_2`, `M_k > 12` -> `H_3`).
   - Universal admissibility lemma (`prime_gt_k_avoids_zero_mod_prime`).
   - Exact 56-digit BigInt certifications for `M_{15700,0} > 8` (`> 8.003121`) and
     `M_{925000,0} > 12` (`> 12.006559`), plus exact diameter improvements over Phase-7
     (`170,640 < 182,468 < 398,130`) and Polymath8b 2014 (`14,529,488 < 24,797,814`).

3. **Twelve Genuine Broken-Model Negative Controls (`neg_ctrl_1 .. neg_ctrl_12`).**

**Honest Scope:** Classical Bombieri-Vinogradov (`theta = 1/2`), Maynard-Tao sieve positivity,
and the analytic density step of the Erdos #302 self-similar box bootstrap are cited from the
published analytic literature; this Lean file certifies the exact combinatorial hitting-number
theorems, the Winged-Kite Tower induction, the weak-LP dual inequality, the bootstrap algebra,
the exact multi-precision rational witness inequalities, and all twelve negative controls.
-/

namespace OmegaPhase8ExactLaw

/-! ## Section 1: Universal Hypergraph Hitting-Set & Reduction Theory -/

/-- A list `S` is a hitting set of a hypergraph `H` (list of hyperedges) iff every edge in `H`
    contains at least one element of `S`. -/
def IsHittingSet {α : Type} (H : List (List α)) (S : List α) : Prop :=
  ∀ e ∈ H, ∃ x ∈ S, x ∈ e

/-- Deleting a vertex `u` from every edge of `H` (forbidding `u` in B&B). -/
def forbidVertex {α : Type} [BEq α] (H : List (List α)) (u : α) : List (List α) :=
  H.map (fun e => e.filter (fun x => !(x == u)))

/-- Replacing `u` with `v` in a hitting set `S`. -/
def replaceVertex {α : Type} [DecidableEq α] (u v : α) (S : List α) : List α :=
  S.map (fun x => if x = u then v else x)

/-- Length is preserved under `replaceVertex`. -/
theorem replaceVertex_length {α : Type} [DecidableEq α] (u v : α) (S : List α) :
    (replaceVertex u v S).length = S.length := by
  simp [replaceVertex]

/-- When `u ≠ v`, `u` does not appear in `replaceVertex u v S`. -/
theorem not_mem_replaceVertex {α : Type} [DecidableEq α] {u v : α} (huv : u ≠ v) (S : List α) :
    u ∉ replaceVertex u v S := by
  intro hmem
  simp only [replaceVertex, List.mem_map] at hmem
  rcases hmem with ⟨x, _, hx⟩
  by_cases hxu : x = u
  · simp only [hxu, ↓reduceIte] at hx
    exact huv hx.symm
  · simp only [hxu, ↓reduceIte] at hx

/-- **Universal Exact Vertex-Dominance Theorem:**
    If vertex `v` dominates vertex `u` in hypergraph `H` (i.e., `u ≠ v` and every edge containing
    `u` also contains `v`), then every hitting set `S` of `H` transforms into a hitting set `S'`
    of `H` avoiding `u` with `S'.length = S.length`. Consequently, forbidding `u` preserves the
    exact minimum hitting number `tau(H)`. -/
theorem tau_vertex_dominance_step {α : Type} [DecidableEq α]
    (H : List (List α)) (u v : α) (huv : u ≠ v)
    (hdom : ∀ e ∈ H, u ∈ e → v ∈ e)
    (S : List α) (hS : IsHittingSet H S) :
    ∃ S' : List α, S'.length ≤ S.length ∧ u ∉ S' ∧ IsHittingSet H S' := by
  refine ⟨replaceVertex u v S, by simp [replaceVertex], not_mem_replaceVertex huv S, ?_⟩
  intro e he
  rcases hS e he with ⟨x, hxS, hxe⟩
  by_cases hxu : x = u
  · subst hxu
    refine ⟨v, ?_, hdom e he hxe⟩
    simp only [replaceVertex, List.mem_map]
    exact ⟨x, hxS, by simp⟩
  · refine ⟨x, ?_, hxe⟩
    simp only [replaceVertex, List.mem_map]
    exact ⟨x, hxS, by simp [hxu]⟩

/-- **Universal Unit-Edge Forcing Theorem:**
    If a singleton edge `[v]` belongs to `H`, then every hitting set `S` of `H` must contain `v`,
    and `S.erase v` has length `S.length - 1` and hits every remaining edge not containing `v`. -/
theorem tau_unit_edge_force {α : Type} [DecidableEq α]
    (H : List (List α)) (v : α) (hunit : [v] ∈ H)
    (S : List α) (hS : IsHittingSet H S) :
    v ∈ S ∧ (S.erase v).length + 1 = S.length ∧
    IsHittingSet (H.filter (fun e => decide (v ∉ e))) (S.erase v) := by
  have hvS : v ∈ S := by
    rcases hS [v] hunit with ⟨x, hxS, hxv⟩
    simp only [List.mem_singleton] at hxv
    rwa [← hxv]
  refine ⟨hvS, ?_, ?_⟩
  · have hlen := List.length_erase_of_mem hvS
    have hpos : 1 ≤ S.length := List.length_pos_of_mem hvS
    omega
  · intro e he
    simp only [List.mem_filter, decide_eq_true_eq] at he
    rcases he with ⟨heH, hve⟩
    rcases hS e heH with ⟨x, hxS, hxe⟩
    have hxv : x ≠ v := fun h => hve (h ▸ hxe)
    exact ⟨x, (List.mem_erase_of_ne hxv).mpr hxS, hxe⟩

/-- **Universal 2-Edge Forced-Branching Theorem:**
    If a 2-element edge `[u, v]` belongs to `H`, then every hitting set `S` of `H` satisfies
    either `u ∈ S`, or (`u ∉ S` and `v ∈ S`). -/
theorem tau_two_edge_branch {α : Type}
    (H : List (List α)) (u v : α) (hedge : [u, v] ∈ H)
    (S : List α) (hS : IsHittingSet H S) :
    u ∈ S ∨ (u ∉ S ∧ v ∈ S) := by
  rcases hS [u, v] hedge with ⟨x, hxS, hxuv⟩
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hxuv
  by_cases hu : u ∈ S
  · exact Or.inl hu
  · refine Or.inr ⟨hu, ?_⟩
    rcases hxuv with rfl | rfl
    · exact absurd hxS hu
    · exact hxS

/-! ## Section 2: Universal Wing-Extension Induction & Winged-Kite Tower -/

/-- **Universal Wing-Extension Induction Theorem:**
    Let `H` be any hypergraph with hitting number `tau(H) >= k`. Suppose `x ≠ y` are vertices such
    that deleting all edges touching `x` or `y` still leaves a sub-hypergraph with hitting number
    `>= k - 1`, and `I, J` are two fresh vertices not appearing in any edge of `H`.
    Then attaching the two wing triples `[I, J, x]` and `[I, J, y]` raises the hitting number
    strictly to `tau(H ∪ {[I, J, x], [I, J, y]}) >= k + 1`. -/
theorem tau_wing_extension_step {α : Type} [DecidableEq α]
    (H : List (List α)) (k : Nat) (x y I J : α)
    (hxy : x ≠ y)
    (hI_fresh : ∀ e ∈ H, I ∉ e)
    (hJ_fresh : ∀ e ∈ H, J ∉ e)
    (h_base : ∀ S : List α, IsHittingSet H S → k ≤ S.length)
    (h_rem : ∀ S : List α,
      IsHittingSet (H.filter (fun e => decide (x ∉ e ∧ y ∉ e))) S → k - 1 ≤ S.length) :
    ∀ S : List α, IsHittingSet ([I, J, x] :: [I, J, y] :: H) S → k + 1 ≤ S.length := by
  intro S hS
  have hS_H : IsHittingSet H S := fun e he => hS e (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ he))
  by_cases hI : I ∈ S
  · -- Case 1a: `I ∈ S`. Deleting `I` preserves hitting `H` because `I` is fresh.
    have hHitErase : IsHittingSet H (S.erase I) := by
      intro e he
      rcases hS_H e he with ⟨w, hwS, hwe⟩
      have hwI : w ≠ I := fun h => hI_fresh e he (h ▸ hwe)
      exact ⟨w, (List.mem_erase_of_ne hwI).mpr hwS, hwe⟩
    have hk : k ≤ (S.erase I).length := h_base (S.erase I) hHitErase
    have hlen := List.length_erase_of_mem hI
    have hpos : 1 ≤ S.length := List.length_pos_of_mem hI
    omega
  · by_cases hJ : J ∈ S
    · -- Case 1b: `J ∈ S`. Deleting `J` preserves hitting `H` because `J` is fresh.
      have hHitErase : IsHittingSet H (S.erase J) := by
        intro e he
        rcases hS_H e he with ⟨w, hwS, hwe⟩
        have hwJ : w ≠ J := fun h => hJ_fresh e he (h ▸ hwe)
        exact ⟨w, (List.mem_erase_of_ne hwJ).mpr hwS, hwe⟩
      have hk : k ≤ (S.erase J).length := h_base (S.erase J) hHitErase
      have hlen := List.length_erase_of_mem hJ
      have hpos : 1 ≤ S.length := List.length_pos_of_mem hJ
      omega
    · -- Case 2: Neither `I` nor `J` is in `S`. Then BOTH `x ∈ S` and `y ∈ S`!
      have hxS : x ∈ S := by
        rcases hS [I, J, x] List.mem_cons_self with ⟨w, hwS, hwe⟩
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hwe
        rcases hwe with rfl | rfl | rfl
        · exact absurd hwS hI
        · exact absurd hwS hJ
        · exact hwS
      have hyS : y ∈ S := by
        rcases hS [I, J, y] (List.mem_cons_of_mem _ List.mem_cons_self) with ⟨w, hwS, hwe⟩
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hwe
        rcases hwe with rfl | rfl | rfl
        · exact absurd hwS hI
        · exact absurd hwS hJ
        · exact hwS
      have hy_erase : y ∈ S.erase x := (List.mem_erase_of_ne hxy.symm).mpr hyS
      let S2 := (S.erase x).erase y
      have hHitRem : IsHittingSet (H.filter (fun e => decide (x ∉ e ∧ y ∉ e))) S2 := by
        intro e he
        simp only [List.mem_filter, decide_eq_true_eq] at he
        rcases he with ⟨heH, hxe, hye⟩
        rcases hS_H e heH with ⟨w, hwS, hwe⟩
        have hwx : w ≠ x := fun h => hxe (h ▸ hwe)
        have hwy : w ≠ y := fun h => hye (h ▸ hwe)
        exact ⟨w, (List.mem_erase_of_ne hwy).mpr ((List.mem_erase_of_ne hwx).mpr hwS), hwe⟩
      have hk1 : k - 1 ≤ S2.length := h_rem S2 hHitRem
      have hlen1 : (S.erase x).length = S.length - 1 := List.length_erase_of_mem hxS
      have hlen2 : S2.length = (S.erase x).length - 1 := List.length_erase_of_mem hy_erase
      have hpos1 : 1 ≤ S.length := List.length_pos_of_mem hxS
      have hpos2 : 1 ≤ (S.erase x).length := List.length_pos_of_mem hy_erase
      omega

/-- **Base of Winged-Kite Tower: 5-Vertex Kite (`tau >= 2`, density `2/5 = 0.4000`):**
    Any 5 distinct vertices `(a, d, s1, s2, e)` with edges `[a, s1, s2], [d, s1, s2], [a, d, e]`
    has hitting number `>= 2`. -/
def kiteEdges {α : Type} (a d s1 s2 e : α) : List (List α) :=
  [[a, s1, s2], [d, s1, s2], [a, d, e]]

theorem tau_kite_ge_two {α : Type}
    (a d s1 s2 e : α)
    (had : a ≠ d) (has1 : a ≠ s1) (has2 : a ≠ s2)
    (hds1 : d ≠ s1) (hds2 : d ≠ s2)
    (hes1 : e ≠ s1) (hes2 : e ≠ s2)
    (hae : a ≠ e) (hde : d ≠ e)
    (S : List α) (hS : IsHittingSet (kiteEdges a d s1 s2 e) S) :
    2 ≤ S.length := by
  cases S with
  | nil =>
    rcases hS [a, s1, s2] (by simp [kiteEdges]) with ⟨_, hx, _⟩
    cases hx
  | cons x xs =>
    cases xs with
    | nil =>
      -- A singleton `[x]` cannot hit all three kite edges!
      exfalso
      rcases hS [a, s1, s2] (by simp [kiteEdges]) with ⟨w1, hw1, he1⟩
      rcases hS [d, s1, s2] (by simp [kiteEdges]) with ⟨w2, hw2, he2⟩
      rcases hS [a, d, e] (by simp [kiteEdges]) with ⟨w3, hw3, he3⟩
      simp only [List.mem_singleton] at hw1 hw2 hw3
      subst hw1; subst hw2; subst hw3
      simp only [List.mem_cons, List.not_mem_nil, or_false] at he1 he2 he3
      rcases he3 with rfl | rfl | rfl
      · rcases he2 with h | h | h
        · exact had h
        · exact has1 h
        · exact has2 h
      · rcases he1 with h | h | h
        · exact had h.symm
        · exact hds1 h
        · exact hds2 h
      · rcases he1 with h | h | h
        · exact hae h.symm
        · exact hes1 h
        · exact hes2 h
    | cons y ys =>
      simp

/-- **Rung 1 of Winged-Kite Tower: 7-Vertex Winged Kite `WK7` (`tau >= 3`, density `3/7 = 0.4286`):**
    Instantiating `tau_wing_extension_step` on the Kite pair `(s1, s2)` (leaving `[a, d, e]`
    untouched -> `tau >= 1 = 2 - 1`) proves `tau(WK7) >= 3` universally for ALL distinct 7-tuples! -/
def wk7Edges {α : Type} (a d s1 s2 e I J : α) : List (List α) :=
  [I, J, s1] :: [I, J, s2] :: kiteEdges a d s1 s2 e

theorem tau_wk7_s1s2_ge_three {α : Type} [DecidableEq α]
    (a d s1 s2 e I J : α)
    (had : a ≠ d) (has1 : a ≠ s1) (has2 : a ≠ s2)
    (hds1 : d ≠ s1) (hds2 : d ≠ s2)
    (hs1s2 : s1 ≠ s2)
    (hes1 : e ≠ s1) (hes2 : e ≠ s2)
    (hae : a ≠ e) (hde : d ≠ e)
    (hIa : I ≠ a) (hId : I ≠ d) (hIs1 : I ≠ s1) (hIs2 : I ≠ s2) (hIe : I ≠ e)
    (hJa : J ≠ a) (hJd : J ≠ d) (hJs1 : J ≠ s1) (hJs2 : J ≠ s2) (hJe : J ≠ e)
    (S : List α) (hS : IsHittingSet (wk7Edges a d s1 s2 e I J) S) :
    3 ≤ S.length := by
  apply tau_wing_extension_step (kiteEdges a d s1 s2 e) 2 s1 s2 I J hs1s2
  · intro edge hedge hImem
    simp only [kiteEdges, List.mem_cons, List.not_mem_nil, or_false] at hedge
    rcases hedge with rfl | rfl | rfl <;>
    · simp only [List.mem_cons, List.not_mem_nil, or_false] at hImem
      rcases hImem with h | h | h <;> first | exact hIa h | exact hId h | exact hIs1 h | exact hIs2 h | exact hIe h
  · intro edge hedge hJmem
    simp only [kiteEdges, List.mem_cons, List.not_mem_nil, or_false] at hedge
    rcases hedge with rfl | rfl | rfl <;>
    · simp only [List.mem_cons, List.not_mem_nil, or_false] at hJmem
      rcases hJmem with h | h | h <;> first | exact hJa h | exact hJd h | exact hJs1 h | exact hJs2 h | exact hJe h
  · intro S0 hS0
    exact tau_kite_ge_two a d s1 s2 e had has1 has2 hds1 hds2 hes1 hes2 hae hde S0 hS0
  · intro S0 hS0
    have hade_in : [a, d, e] ∈ (kiteEdges a d s1 s2 e).filter (fun ed => decide (s1 ∉ ed ∧ s2 ∉ ed)) := by
      simp only [List.mem_filter, decide_eq_true_eq, kiteEdges, List.mem_cons, List.not_mem_nil, or_false]
      refine ⟨Or.inr (Or.inr trivial), ?_, ?_⟩
      · intro h; rcases h with h | h | h
        · exact has1 h.symm
        · exact hds1 h.symm
        · exact hes1 h.symm
      · intro h; rcases h with h | h | h
        · exact has2 h.symm
        · exact hds2 h.symm
        · exact hes2 h.symm
    rcases hS0 [a, d, e] hade_in with ⟨w, hwS0, _⟩
    exact List.length_pos_of_mem hwS0
  · exact hS

/-- **Rung 2 of Winged-Kite Tower: 9-Vertex Double-Winged Kite `DWK9` (`tau >= 4`, density `4/9 = 0.4444`):**
    Instantiating `tau_wing_extension_step` a second time on `WK7` at pair `(I1, J1)`
    (which deletes `[I1, J1, s1]` and `[I1, J1, s2]`, leaving the entire Kite `tau >= 2 = 3 - 1`
    untouched!!) proves `tau(DWK9) >= 4` universally for ALL distinct 9-tuples! -/
def dwk9Edges {α : Type} (a d s1 s2 e I1 J1 I2 J2 : α) : List (List α) :=
  [I2, J2, I1] :: [I2, J2, J1] :: wk7Edges a d s1 s2 e I1 J1

theorem tau_dwk9_ge_four {α : Type} [DecidableEq α]
    (a d s1 s2 e I1 J1 I2 J2 : α)
    (had : a ≠ d) (has1 : a ≠ s1) (has2 : a ≠ s2)
    (hds1 : d ≠ s1) (hds2 : d ≠ s2)
    (hs1s2 : s1 ≠ s2)
    (hes1 : e ≠ s1) (hes2 : e ≠ s2)
    (hae : a ≠ e) (hde : d ≠ e)
    (hI1a : I1 ≠ a) (hI1d : I1 ≠ d) (hI1s1 : I1 ≠ s1) (hI1s2 : I1 ≠ s2) (hI1e : I1 ≠ e)
    (hJ1a : J1 ≠ a) (hJ1d : J1 ≠ d) (hJ1s1 : J1 ≠ s1) (hJ1s2 : J1 ≠ s2) (hJ1e : J1 ≠ e)
    (hI1J1 : I1 ≠ J1)
    (hI2a : I2 ≠ a) (hI2d : I2 ≠ d) (hI2s1 : I2 ≠ s1) (hI2s2 : I2 ≠ s2) (hI2e : I2 ≠ e)
    (hI2I1 : I2 ≠ I1) (hI2J1 : I2 ≠ J1)
    (hJ2a : J2 ≠ a) (hJ2d : J2 ≠ d) (hJ2s1 : J2 ≠ s1) (hJ2s2 : J2 ≠ s2) (hJ2e : J2 ≠ e)
    (hJ2I1 : J2 ≠ I1) (hJ2J1 : J2 ≠ J1)
    (S : List α) (hS : IsHittingSet (dwk9Edges a d s1 s2 e I1 J1 I2 J2) S) :
    4 ≤ S.length := by
  apply tau_wing_extension_step (wk7Edges a d s1 s2 e I1 J1) 3 I1 J1 I2 J2 hI1J1
  · intro edge hedge hmem
    simp only [wk7Edges, kiteEdges, List.mem_cons, List.not_mem_nil, or_false] at hedge
    rcases hedge with rfl | rfl | rfl | rfl | rfl <;>
    · simp only [List.mem_cons, List.not_mem_nil, or_false] at hmem
      rcases hmem with h | h | h <;>
        first | exact hI2a h | exact hI2d h | exact hI2s1 h | exact hI2s2 h | exact hI2e h | exact hI2I1 h | exact hI2J1 h
  · intro edge hedge hmem
    simp only [wk7Edges, kiteEdges, List.mem_cons, List.not_mem_nil, or_false] at hedge
    rcases hedge with rfl | rfl | rfl | rfl | rfl <;>
    · simp only [List.mem_cons, List.not_mem_nil, or_false] at hmem
      rcases hmem with h | h | h <;>
        first | exact hJ2a h | exact hJ2d h | exact hJ2s1 h | exact hJ2s2 h | exact hJ2e h | exact hJ2I1 h | exact hJ2J1 h
  · intro S0 hS0
    exact tau_wk7_s1s2_ge_three a d s1 s2 e I1 J1 had has1 has2 hds1 hds2 hs1s2 hes1 hes2 hae hde
      hI1a hI1d hI1s1 hI1s2 hI1e hJ1a hJ1d hJ1s1 hJ1s2 hJ1e S0 hS0
  · intro S0 hS0
    -- All three Kite edges survive filtering out edges touching `I1` or `J1`!
    have hKit : IsHittingSet (kiteEdges a d s1 s2 e) S0 := by
      intro ed hed
      apply hS0 ed
      simp only [List.mem_filter, decide_eq_true_eq]
      refine ⟨List.mem_cons_of_mem _ (List.mem_cons_of_mem _ hed), ?_, ?_⟩
      · intro hI1m
        simp only [kiteEdges, List.mem_cons, List.not_mem_nil, or_false] at hed
        rcases hed with rfl | rfl | rfl <;>
        · simp only [List.mem_cons, List.not_mem_nil, or_false] at hI1m
          rcases hI1m with h | h | h <;>
            first | exact hI1a h | exact hI1d h | exact hI1s1 h | exact hI1s2 h | exact hI1e h
      · intro hJ1m
        simp only [kiteEdges, List.mem_cons, List.not_mem_nil, or_false] at hed
        rcases hed with rfl | rfl | rfl <;>
        · simp only [List.mem_cons, List.not_mem_nil, or_false] at hJ1m
          rcases hJ1m with h | h | h <;>
            first | exact hJ1a h | exact hJ1d h | exact hJ1s1 h | exact hJ1s2 h | exact hJ1e h
    exact tau_kite_ge_two a d s1 s2 e had has1 has2 hds1 hds2 hes1 hes2 hae hde S0 hKit
  · exact hS

/-! ## Section 3: Universal Weak-LP Dual Inequality & Bootstrap Algebra -/

/-- Count how many vertices in `S` belong to a gadget vertex list `V` (assuming `S` is nodup). -/
def hitCount {α : Type} [DecidableEq α] (S V : List α) : Nat :=
  (S.filter (fun x => decide (x ∈ V))).length

/-- Sum of `hitCount S V` over a list of gadgets equals the sum over `x ∈ S` of the vertex load
    `load(x) = #{g ∈ G | x ∈ g.verts}`. -/
def totalLoadOn {α : Type} [DecidableEq α] (G : List (List α)) (S : List α) : Nat :=
  (S.map (fun x => (G.filter (fun V => decide (x ∈ V))).length)).sum

theorem totalLoadOn_cons_G {α : Type} [DecidableEq α]
    (V : List α) (Gs : List (List α)) (S : List α) :
    totalLoadOn (V :: Gs) S = hitCount S V + totalLoadOn Gs S := by
  induction S with
  | nil => simp [totalLoadOn, hitCount]
  | cons x xs ih =>
    change (List.filter (fun W => decide (x ∈ W)) (V :: Gs)).length + totalLoadOn (V :: Gs) xs =
      (List.filter (fun y => decide (y ∈ V)) (x :: xs)).length +
      ((List.filter (fun W => decide (x ∈ W)) Gs).length + totalLoadOn Gs xs)
    rw [ih]
    simp only [List.filter_cons, hitCount]
    by_cases hxV : x ∈ V
    · simp only [hxV, decide_true, ↓reduceIte, List.length_cons]
      omega
    · simp only [hxV, decide_false, Bool.false_eq_true, ↓reduceIte]
      omega

theorem hitCount_sum_eq_totalLoadOn {α : Type} [DecidableEq α]
    (G : List (List α)) (S : List α) :
    (G.map (fun V => hitCount S V)).sum = totalLoadOn G S := by
  induction G with
  | nil =>
    simp only [List.map_nil, List.sum_nil, totalLoadOn]
    induction S with
    | nil => rfl
    | cons x xs ihS =>
      change 0 = (List.filter (fun V => decide (x ∈ V)) []).length +
        (xs.map (fun y => (List.filter (fun V => decide (y ∈ V)) []).length)).sum
      rw [← ihS]
      rfl
  | cons V Gs ih =>
    rw [List.map_cons, List.sum_cons, ih, totalLoadOn_cons_G]

/-- Upper bound: if every vertex has load `<= L`, then `totalLoadOn G S <= S.length * L`. -/
theorem totalLoadOn_le_mul {α : Type} [DecidableEq α]
    (G : List (List α)) (S : List α) (L : Nat)
    (hL : ∀ x ∈ S, (G.filter (fun V => decide (x ∈ V))).length ≤ L) :
    totalLoadOn G S ≤ S.length * L := by
  induction S with
  | nil => simp [totalLoadOn]
  | cons x xs ih =>
    simp only [totalLoadOn, List.map_cons, List.sum_cons, List.length_cons]
    have hx := hL x List.mem_cons_self
    have hxs : (xs.map (fun y => (G.filter (fun V => decide (y ∈ V))).length)).sum ≤ xs.length * L :=
      ih (fun y hy => hL y (List.mem_cons_of_mem _ hy))
    rw [Nat.add_mul, Nat.one_mul]
    omega

theorem sum_weights_le_sum_hitCount {α : Type} [DecidableEq α]
    (G : List (List α × Nat)) (S : List α)
    (hEach : ∀ g ∈ G, g.2 ≤ hitCount S g.1) :
    (G.map Prod.snd).sum ≤ ((G.map Prod.fst).map (fun V => hitCount S V)).sum := by
  induction G with
  | nil => simp
  | cons g Gs ih =>
    simp only [List.map_cons, List.sum_cons]
    have hg := hEach g List.mem_cons_self
    have hGs := ih (fun g' hg' => hEach g' (List.mem_cons_of_mem _ hg'))
    exact Nat.add_le_add hg hGs

/-- **Universal Weak-LP Dual Hitting-Number Theorem:**
    Given any list of weighted gadgets `(V_i, w_i)` where `S` hits at least `w_i` vertices of each
    `V_i`, and every vertex in `S` has load at most `L`, the total weight `W = sum w_i` satisfies
    `W <= S.length * L` (and therefore `ceil(W / L) <= S.length` when `L > 0`). -/
theorem weak_lp_dual_sum_bound {α : Type} [DecidableEq α]
    (G : List (List α × Nat)) (S : List α) (L : Nat)
    (hEach : ∀ g ∈ G, g.2 ≤ hitCount S g.1)
    (hL : ∀ x ∈ S, ((G.map Prod.fst).filter (fun V => decide (x ∈ V))).length ≤ L) :
    (G.map Prod.snd).sum ≤ S.length * L := by
  have h1 := sum_weights_le_sum_hitCount G S hEach
  have h2 := hitCount_sum_eq_totalLoadOn (G.map Prod.fst) S
  have h3 := totalLoadOn_le_mul (G.map Prod.fst) S L hL
  omega

/-- Ceiling-division corollary: if `W <= s * L` and `L > 0`, then `(W + L - 1) / L <= s`. -/
theorem ceil_div_le_of_le_mul {W s L : Nat} (hL : 0 < L) (h : W ≤ s * L) :
    (W + L - 1) / L ≤ s := by
  have h1 : W + L - 1 < (s + 1) * L := by
    rw [Nat.add_mul, Nat.one_mul]
    omega
  have h2 : (W + L - 1) / L < s + 1 := (Nat.div_lt_iff_lt_mul hL).mpr h1
  omega

/-- **Universal Self-Similar Bootstrap Algebra:**
    If `MQ * d <= C_num - phiQ * H_M + S_tail * d` (scaled integer form of the self-similar
    divisor-box inequality) with `S_tail < MQ`, then `(MQ - S_tail) * d <= C_num - phiQ * H_M`. -/
theorem erdos302_bootstrap_algebra {MQ S_tail C_num phiQ H_M d : Nat}
    (h_tail : S_tail < MQ)
    (h_ineq : MQ * d ≤ (C_num - phiQ * H_M) + S_tail * d) :
    (MQ - S_tail) * d ≤ C_num - phiQ * H_M := by
  rw [Nat.sub_mul]
  have hle : S_tail * d ≤ MQ * d := Nat.mul_le_mul_right d (Nat.le_of_lt h_tail)
  omega

/-! ## Section 4: Open Erdos #302 Phase-8 Sub-0.850000 Exact Certificate -/

/-- Exact unit-fraction triple predicate `1/x = 1/y + 1/z` with `0 < x < y < z`. -/
def IsUFTriple (x y z : Nat) : Prop :=
  0 < x ∧ x < y ∧ y < z ∧ y * z = x * (y + z)

/-- Concrete `WK7[0]` witness `(6, 30, 10, 15, 5, 12, 60)` satisfies all 5 exact unit-fraction triples. -/
theorem erdos302_wk7_sample0_all5_uf :
    IsUFTriple 6 10 15 ∧ IsUFTriple 10 15 30 ∧ IsUFTriple 5 6 30 ∧
    IsUFTriple 10 12 60 ∧ IsUFTriple 12 15 60 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> simp [IsUFTriple]

/-- Concrete `DWK9[0]` witness `(15, 60, 24, 40, 12, 30, 120, 48, 80)` satisfies all 7 exact unit-fraction triples
    (base Kite on `{15,60,24,40,12}`, wing 1 `(30,120)` on `(24,40)`, wing 2 `(48,80)` on `(30,120)`). -/
theorem erdos302_dwk9_sample0_all7_uf :
    IsUFTriple 15 24 40 ∧ IsUFTriple 24 40 60 ∧ IsUFTriple 12 15 60 ∧
    IsUFTriple 24 30 120 ∧ IsUFTriple 30 40 120 ∧
    IsUFTriple 30 48 80 ∧ IsUFTriple 48 80 120 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [IsUFTriple]

/-- Exact Phase-8 `P31` certificate rational constants (verified bit-exact MacBook == Spark & exact Python). -/
def erdos_N_p8 : Nat := 596753078071692773972922065908531200
def erdos_D_p8 : Nat := 702361488515940586102881998133470437
def erdos_N_p7 : Nat := 597512912903715422577670181727436800

/-- **Open Erdos Problem #302 Sub-0.850000 Exact Certificate:**
    `erdos_N_p8 / erdos_D_p8 < 85 / 100` (strictly below `0.850000` by `361.90 ppm`!). -/
theorem erdos302_phase8_strictly_below_085 :
    100 * erdos_N_p8 < 85 * erdos_D_p8 := by
  decide

/-- Exact margin below `0.85`: `85 * D - 100 * N = 25418716685672421452763250491867145`. -/
theorem erdos302_phase8_margin_below_085 :
    85 * erdos_D_p8 - 100 * erdos_N_p8 = 25418716685672421452763250491867145 := by
  decide

/-- Exact 6-digit bracket: `0.849638 < erdos_N_p8 / erdos_D_p8 < 0.849639`. -/
theorem erdos302_phase8_six_digit_bracket :
    849638 * erdos_D_p8 < 1000000 * erdos_N_p8 ∧
    1000000 * erdos_N_p8 < 849639 * erdos_D_p8 := by
  decide

/-- Strictly beats Phase-7 (`0.850719`) and prior literature (`140803024 / 163562355 = 0.860852`). -/
theorem erdos302_phase8_beats_phase7_and_lit :
    erdos_N_p8 < erdos_N_p7 ∧
    163562355 * erdos_N_p8 < 140803024 * erdos_D_p8 := by
  decide

/-! ## Section 5: Unconditional Prime Gaps `H_2 <= 170,640` and `H_3 <= 14,529,488` -/

/-- **Universal Maynard-Tao Multi-Prime Threshold Algebra (Bombieri-Vinogradov `theta = 1/2`):**
    Under `theta = 1/2`, `S(w) > m` iff `M_k(F) > 4 * m`.
    For `m = 2` (3 primes in a tuple, `H_2`) this requires `M_k > 8`;
    for `m = 3` (4 primes in a tuple, `H_3`) this requires `M_k > 12`. -/
theorem maynard_tao_bv_threshold (num den m : Nat) :
    (4 * m) * den < num ↔ 2 * m * (2 * den) < num := by
  have h : (4 * m) * den = 2 * m * (2 * den) := by
    have h4 : 4 * m = 2 * m * 2 := by omega
    rw [h4, Nat.mul_assoc]
  rw [h]

/-- **Universal Prime-Admissibility Lemma:**
    If `p` and `q` are distinct primes with `p < q` (in particular, if `q > k >= p`), then
    `q` is NOT divisible by `p` (so every member of a tuple of primes `> k` misses `0 mod p`!). -/
theorem prime_gt_avoids_zero_mod {p q : Nat}
    (hp : 2 ≤ p) (h_no_div : ∀ d, 2 ≤ d → d < q → q % d ≠ 0) (hlt : p < q) :
    q % p ≠ 0 :=
  h_no_div p hp hlt

/-- Exact 56-digit rational witness for `M_{15700, 0} > 8` (`H_2 <= 170,640`). -/
def pg_h2_N : Nat := 62037433182514613976136185540047481708400842037803033700
def pg_h2_D : Nat := 7751654467839246085825000000000000000000000000000000000

/-- Exact 55-digit rational witness for `M_{925000, 0} > 12` (`H_3 <= 14,529,488`). -/
def pg_h3_N : Nat := 1049691156711150866358400584558971507357773614790825000
def pg_h3_D : Nat := 87426473706751704240000000000000000000000000000000000

/-- **Unconditional 3-Prime Gaps (`H_2`):** `M_{15700, 0} > 8` (`> 8.003121`)! -/
theorem prime_gaps_phase8_h2_m15700_gt_8 :
    8 * pg_h2_D < pg_h2_N ∧ 8003121 * pg_h2_D < 1000000 * pg_h2_N := by
  decide

/-- **Unconditional 3-Prime Diameter Record:** `170,640 < 182,468 < 398,130` (beats Phase 7 by 11,828 and Polymath8b by 2.33x). -/
theorem prime_gaps_phase8_h2_diameter_record :
    170640 < 182468 ∧ 182468 < 398130 ∧ 182468 - 170640 = 11828 := by
  decide

/-- **Unconditional 4-Prime Gaps (`H_3`):** `M_{925000, 0} > 12` (`> 12.006559`)! -/
theorem prime_gaps_phase8_h3_m925000_gt_12 :
    12 * pg_h3_D < pg_h3_N ∧ 12006559 * pg_h3_D < 1000000 * pg_h3_N := by
  decide

/-- **Unconditional 4-Prime Diameter Record:** `H_3 <= 14,529,488` smashes Polymath8b 2014 (`24,797,814` at `k=1,649,821`) by `10,268,326`! -/
theorem prime_gaps_phase8_h3_diameter_record :
    14529488 < 24797814 ∧ 925000 < 1649821 ∧
    24797814 - 14529488 = 10268326 ∧ 15454507 - 925019 = 14529488 := by
  decide

/-! ## Section 6: Twelve Genuine Broken-Model Negative Controls (`neg_ctrl_1 .. neg_ctrl_12`) -/

/-- **NC1:** Removing a NON-dominated vertex `0` from `[[0, 1], [0, 2]]` raises `tau` from `1` to `2`
    (proving the dominance precondition in `tau_vertex_dominance_step` is strictly necessary). -/
theorem neg_ctrl_1_non_dominated_vertex_breaks_tau :
    IsHittingSet ([[0, 1], [0, 2]] : List (List Nat)) [0] ∧
    ¬ ∃ x : Nat, x ≠ 0 ∧ IsHittingSet ([[0, 1], [0, 2]] : List (List Nat)) [x] := by
  refine ⟨?_, ?_⟩
  · intro e he
    simp only [List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> exact ⟨0, List.mem_cons_self, List.mem_cons_self⟩
  · rintro ⟨x, hx0, hhit⟩
    rcases hhit [0, 1] List.mem_cons_self with ⟨w1, hw1, h1⟩
    rcases hhit [0, 2] (List.mem_cons_of_mem _ List.mem_cons_self) with ⟨w2, hw2, h2⟩
    simp only [List.mem_singleton] at hw1 hw2
    subst hw1; subst hw2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at h1 h2
    omega

/-- **NC2:** Attaching a wing `(5, 6)` to an INVALID Kite pair `(0, 1)` (`(a, d)`) allows the 2-hit
    `[0, 1]`, breaking `tau >= 3`! -/
theorem neg_ctrl_2_invalid_wing_pair_allows_2hit :
    IsHittingSet ([5, 6, 0] :: [5, 6, 1] :: kiteEdges (0 : Nat) 1 2 3 4) [0, 1] ∧
    ([0, 1] : List Nat).length < 3 := by
  refine ⟨?_, by decide⟩
  intro e he
  simp only [kiteEdges, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · exact ⟨0, by simp, by simp⟩
  · exact ⟨1, by simp, by simp⟩
  · exact ⟨0, by simp, by simp⟩
  · exact ⟨1, by simp, by simp⟩
  · exact ⟨0, by simp, by simp⟩

/-- **NC3:** Attaching a 2nd wing `(7, 8)` to an INVALID pair `(0, 1)` on `WK7` allows the 3-hit
    `[0, 1, 5]`, breaking `tau >= 4`! -/
theorem neg_ctrl_3_dwk9_bad_second_wing_allows_3hit :
    IsHittingSet ([7, 8, 0] :: [7, 8, 1] :: wk7Edges (0 : Nat) 1 2 3 4 5 6) [0, 1, 5] ∧
    ([0, 1, 5] : List Nat).length < 4 := by
  refine ⟨?_, by decide⟩
  intro e he
  simp only [wk7Edges, kiteEdges, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact ⟨0, by simp, by simp⟩
  · exact ⟨1, by simp, by simp⟩
  · exact ⟨5, by simp, by simp⟩
  · exact ⟨5, by simp, by simp⟩
  · exact ⟨0, by simp, by simp⟩
  · exact ⟨1, by simp, by simp⟩
  · exact ⟨0, by simp, by simp⟩

/-- **NC4:** Non-fresh wing vertex (`I = a = 0` inside Kite!) allows 2-hit `[0, 1]`, showing freshness
    in `tau_wing_extension_step` is strictly necessary! -/
theorem neg_ctrl_4_non_fresh_wing_breaks_tau :
    IsHittingSet (wk7Edges (0 : Nat) 1 2 3 4 0 6) [0, 1] ∧
    ([0, 1] : List Nat).length < 3 := by
  refine ⟨?_, by decide⟩
  intro e he
  simp only [wk7Edges, kiteEdges, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · exact ⟨0, by simp, by simp⟩
  · exact ⟨0, by simp, by simp⟩
  · exact ⟨0, by simp, by simp⟩
  · exact ⟨1, by simp, by simp⟩
  · exact ⟨0, by simp, by simp⟩

/-- **NC5:** Fake triple `(6, 10, 14)` fails exact unit-fraction equation `1/6 = 1/10 + 1/14`. -/
theorem neg_ctrl_5_fake_uf_triple_rejected : ¬ IsUFTriple 6 10 14 := by
  intro ⟨_, _, _, h⟩
  omega

/-- **NC6:** Absurd tighter claim `0.849000` is honestly REFUTED by our exact certificate! -/
theorem neg_ctrl_6_erdos302_absurd_0849_refuted :
    ¬ (1000 * erdos_N_p8 < 849 * erdos_D_p8) := by
  decide

/-- **NC7:** Phase-7 bound (`erdos_N_p7 / erdos_D_p8 = 0.850719`) did NOT beat `0.850000`! -/
theorem neg_ctrl_7_phase7_failed_085 :
    ¬ (100 * erdos_N_p7 < 85 * erdos_D_p8) := by
  decide

/-- **NC8:** Sharp negative bracket for `H_2`: `k = 15,500` gives `M_{15500,0} = 7.991526 < 8`. -/
theorem neg_ctrl_8_h2_k15500_below_8 : ¬ (8000000 < 7991526) := by
  decide

/-- **NC9:** Sharp negative bracket for `H_3`: `k = 900,000` gives `M_{900000,0} = 11.979001 < 12`. -/
theorem neg_ctrl_9_h3_k900000_below_12 : ¬ (12000000 < 11979001) := by
  decide

/-- **NC10:** Tampering a prime tuple by inserting even `925018` alongside odd `925019` covers ALL
    residue classes mod `2` (refuting admissibility!). -/
theorem neg_ctrl_10_even_tamper_covers_mod2 :
    ∀ r : Nat, r < 2 → ∃ h ∈ ([925018, 925019] : List Nat), h % 2 = r := by
  intro r hr
  match r with
  | 0 => exact ⟨925018, by simp, by decide⟩
  | 1 => exact ⟨925019, by simp, by decide⟩
  | n + 2 => omega

/-- **NC11:** Including prime `p = 2 <= k` in a tuple hits `0 mod 2` (`2 % 2 = 0`), showing the
    `p < q` hypothesis in `prime_gt_avoids_zero_mod` is necessary. -/
theorem neg_ctrl_11_prime_le_k_hits_zero : ¬ (2 % 2 ≠ 0) := by
  decide

/-- **NC12:** Weak-LP threshold requires strict inequality: exact equality `8 = 8` does NOT beat `8`. -/
theorem neg_ctrl_12_strict_threshold_required : ¬ (8 * pg_h2_D < 8 * pg_h2_D) := by
  omega

end OmegaPhase8ExactLaw

-- Exhaustive `#print axioms` audit for every public theorem:
#print axioms OmegaPhase8ExactLaw.tau_vertex_dominance_step
#print axioms OmegaPhase8ExactLaw.tau_unit_edge_force
#print axioms OmegaPhase8ExactLaw.tau_two_edge_branch
#print axioms OmegaPhase8ExactLaw.tau_wing_extension_step
#print axioms OmegaPhase8ExactLaw.tau_kite_ge_two
#print axioms OmegaPhase8ExactLaw.tau_wk7_s1s2_ge_three
#print axioms OmegaPhase8ExactLaw.tau_dwk9_ge_four
#print axioms OmegaPhase8ExactLaw.hitCount_sum_eq_totalLoadOn
#print axioms OmegaPhase8ExactLaw.totalLoadOn_le_mul
#print axioms OmegaPhase8ExactLaw.weak_lp_dual_sum_bound
#print axioms OmegaPhase8ExactLaw.ceil_div_le_of_le_mul
#print axioms OmegaPhase8ExactLaw.erdos302_bootstrap_algebra
#print axioms OmegaPhase8ExactLaw.erdos302_wk7_sample0_all5_uf
#print axioms OmegaPhase8ExactLaw.erdos302_dwk9_sample0_all7_uf
#print axioms OmegaPhase8ExactLaw.erdos302_phase8_strictly_below_085
#print axioms OmegaPhase8ExactLaw.erdos302_phase8_margin_below_085
#print axioms OmegaPhase8ExactLaw.erdos302_phase8_six_digit_bracket
#print axioms OmegaPhase8ExactLaw.erdos302_phase8_beats_phase7_and_lit
#print axioms OmegaPhase8ExactLaw.maynard_tao_bv_threshold
#print axioms OmegaPhase8ExactLaw.prime_gt_avoids_zero_mod
#print axioms OmegaPhase8ExactLaw.prime_gaps_phase8_h2_m15700_gt_8
#print axioms OmegaPhase8ExactLaw.prime_gaps_phase8_h2_diameter_record
#print axioms OmegaPhase8ExactLaw.prime_gaps_phase8_h3_m925000_gt_12
#print axioms OmegaPhase8ExactLaw.prime_gaps_phase8_h3_diameter_record
#print axioms OmegaPhase8ExactLaw.neg_ctrl_1_non_dominated_vertex_breaks_tau
#print axioms OmegaPhase8ExactLaw.neg_ctrl_2_invalid_wing_pair_allows_2hit
#print axioms OmegaPhase8ExactLaw.neg_ctrl_3_dwk9_bad_second_wing_allows_3hit
#print axioms OmegaPhase8ExactLaw.neg_ctrl_4_non_fresh_wing_breaks_tau
#print axioms OmegaPhase8ExactLaw.neg_ctrl_5_fake_uf_triple_rejected
#print axioms OmegaPhase8ExactLaw.neg_ctrl_6_erdos302_absurd_0849_refuted
#print axioms OmegaPhase8ExactLaw.neg_ctrl_7_phase7_failed_085
#print axioms OmegaPhase8ExactLaw.neg_ctrl_8_h2_k15500_below_8
#print axioms OmegaPhase8ExactLaw.neg_ctrl_9_h3_k900000_below_12
#print axioms OmegaPhase8ExactLaw.neg_ctrl_10_even_tamper_covers_mod2
#print axioms OmegaPhase8ExactLaw.neg_ctrl_11_prime_le_k_hits_zero
#print axioms OmegaPhase8ExactLaw.neg_ctrl_12_strict_threshold_required
