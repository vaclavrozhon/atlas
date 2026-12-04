import GroupD.Online
namespace TCS500.Full.D
noncomputable section
open AtlasA.RAM
open scoped BigOperators Classical
def finished {w} (p : Program) : Nat → State w → Option (State w)
  | 0,_ => none
  | t+1,s => match step p s with | .halt _ => some s | .go u => finished p t u | .draw _ => none
def staticDictionary := ∀ d ≥ 1, ∃ (p q : Program) (C : Nat), 3≤C ∧
  restricted true false false true true p ∧ restricted true false false true true q ∧
  ∀ n ≥ 2, ∀ w ≥ clog (n+1), w≤d*clog (n+1) →
  ∀ rows : List (Fin (2^w) × Fin (2^w)), rows.length=n → (rows.map Prod.fst).Nodup →
  let raw := rows.flatMap (fun (k,v) => [k.val,v.val])
  let s : State w := {init w [] [n,w] with limit:=C*n, mem:=fun a => BitVec.ofNat w (raw.getD a 0)}
  ∃ doneS, finished p (C*n) s=some doneS ∧ ∀ key : Fin (2^w),
    let query : State w := {init w [] [n,w,key.val] with limit:=C*n,mem:=doneS.mem}
    detOut q C query (fun out => out=match rows.find? (fun kv => kv.1=key) with
      | none => [0,0] | some (_,v) => [1,v.val])
def setDisjoint := ∀ (p q : Program) (S T : Nat → Nat),
  restricted false true false true true p → restricted false true false true true q →
  (∀ N ≥ 2, N≤S N ∧ S N≤N^2 ∧ 1≤T N) →
  (∀ N ≥ 2, ∀ sets : List (List Nat), sets≠[] → (sets.map List.length).sum=N →
    (∀ A ∈ sets, A.Nodup ∧ A≠[] ∧ ∀ j ∈ A, 1≤j ∧ j≤N) →
    let w := ⌈10*lg (N+2)⌉₊
    let s := init w ([N,sets.length]++sets.flatMap (fun A => A.length::A)) []
    ∃ t : Nat,
      let pre := fun (r : Fin t → BitVec w) => AtlasA.RAM.run p t r s
      (∀ r, ∃ b v, pre r=some (b,v) ∧ v.length≤S N) ∧
      ∀ i j : Fin sets.length,
      let result := fun (a : (Fin t → Fin (2^w)) × (Fin (T N) → Fin (2^w))) => do
        let (_,v) ← pre (fun z => BitVec.ofNat w (a.1 z).val)
        AtlasA.RAM.run q (T N) (fun z => BitVec.ofNat w (a.2 z).val) (init w v [N,sets.length,i.val+1,j.val+1,v.length])
      (∀ a, (result a).isSome) ∧
      2*Fintype.card ((Fin t → Fin (2^w)) × (Fin (T N) → Fin (2^w))) ≤
        3*countTrue (fun a => ∃ b o, result a=some (b,o) ∧ (b=true ↔ ∀ z ∈ sets[i], z ∉ sets[j]))) →
  ∃ (c : ℝ) (b N₀ : Nat), 0<c ∧ ∀ N ≥ max 2 N₀, c*N^2 ≤ S N*(T N)^2*(lg (N+2))^b
end
end TCS500.Full.D
