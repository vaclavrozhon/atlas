import GroupC.Games
import GroupC.Word
namespace Atlas500.GroupC
open AtlasA
noncomputable section

inductive Port where | wait | emit (b : Bool) | queryBit (b : Bool) | submit
structure OracleTM where
  states : ℕ
  alphabet : ℕ
  tapes : ℕ
  step : Fin (states+1) → (Fin (tapes+1) → Fin (alphabet+3)) → Bool → Bool →
    Option (Fin (states+1) × (Fin (tapes+1) → Fin (alphabet+3)) × (Fin (tapes+1) → Motion) × Port)
structure OState (M : OracleTM) where
  q : Fin (M.states+1)
  tape : Fin (M.tapes+1) → ℤ → Fin (M.alphabet+3)
  heads : Fin (M.tapes+1) → ℤ
  pending : Bits
  reply : Bool
  output : Bits
def oStart (M : OracleTM) (x : Bits) : OState M :=
  ⟨0,fun j p => if j=0 ∧ 0 ≤ p then match x[p.toNat]? with
    | some false => 1 | some true => 2 | none => 0 else 0, fun _ => 0,[],false,[]⟩
def oRun (M : OracleTM) (O : Bits → Bool) : (t : ℕ) → Cube t → OState M → Option Bits
  | 0,_,_ => none
  | t+1,r,s => match M.step s.q (fun i => s.tape i (s.heads i)) s.reply (r 0) with
    | none => some s.output.reverse
    | some (q,wr,mv,op) =>
      let z : OState M := ⟨q,fun i => Function.update (s.tape i) (s.heads i) (wr i),
        fun i => shift (s.heads i) (mv i),s.pending,s.reply,s.output⟩
      oRun M O t (fun i => r i.succ) (match op with | .wait => z | .emit b => {z with output:=b::z.output} | .queryBit b => {z with pending:=b::z.pending} | .submit => {z with pending:=[],reply:=O z.pending.reverse})
def TCS2861 : Prop := by
  classical
  exact ∃ (M : OracleTM) (a b : ℕ), ∀ n, 1 ≤ n → ∀ (I : Subsets n → Prop) (p : Fin n → ℚ),
    (matroid I) → let basis (B : Subsets n) := I B ∧ ∀ S, B ⊂ S → ¬I S
    let marg (Q : Subsets n → ℝ) (i : Fin n) := ∑ S ∈ Finset.univ.filter (fun S : Subsets n => i ∈ S), Q S
    (∃ Q, law Q ∧ (∀ S, ¬basis S → Q S=0) ∧ ∀ i, marg Q i=p i) →
    let x := codeNat n++(List.ofFn fun i => ratBits (p i)).flatten
    let O (s : Bits) := decide (∃ S, s=setBits S ∧ I S)
    let doneBy (t : ℕ) := avg (fun r : Cube t => if (oRun M O t r (oStart M x)).isSome then 1 else 0)
    let Q (S : Subsets n) := sSup {v : ℝ | ∃ t, v=avg (fun r : Cube t =>
      if oRun M O t r (oStart M x)=some (setBits S) then 1 else 0)}
    (∀ t, (∑ j ∈ Finset.range t, (1-doneBy j)) ≤ poly a b (n+x.length)) ∧
    (∀ t r y, oRun M O t r (oStart M x)=some y → ∃ S, basis S ∧ setBits S=y) ∧
    (∀ i, marg Q i=p i) ∧ ∀ i (f : Subsets n → ℝ), (∀ A B, A ⊆ B → f A ≤ f B) →
      (∑ S ∈ Finset.univ.filter (fun S : Subsets n => i ∈ S), Q S * f (S.erase i)) ≤
      (p i:ℝ)* ∑ S, Q S*f (S.erase i)

abbrev Interval (n : ℕ) := Fin n × ℕ × ℕ
def generalSchedule {n} (p release : Fin n → ℕ) (S : List (Interval n)) : Prop :=
  let horizon := (List.ofFn release).foldl max 0 + (List.ofFn p).sum
  (∀ z ∈ S, release z.1 ≤ z.2.1 ∧ z.2.1 < z.2.2 ∧ z.2.2 ≤ horizon) ∧
  (∀ t : ℕ, (S.filter (fun z => z.2.1 ≤ t ∧ t < z.2.2)).length ≤ 1) ∧
  ∀ i, ((S.filter (fun z => z.1=i)).map (fun z => z.2.2-z.2.1)).sum=p i
def scheduleCost {n} (F : Fin n → List (ℕ × ℚ)) (S : List (Interval n)) :=
  ∑ i, let t := ((S.filter (fun z => z.1=i)).map (fun z => z.2.2)).foldl max 0
       (((F i).filter (fun z => z.1 ≤ t)).getLast?.map Prod.snd).getD 0
def TCS7478 : Prop := ∃ K : ℝ, 1 ≤ K ∧ detPoly (fun x r =>
  ∀ n (p rel : Fin n → ℕ) (F : Fin n → List (ℕ × ℚ)), (∀ i, 0 < p i) →
    (∀ i, ((F i).head?.map Prod.fst)=some 0 ∧ (F i).Pairwise (fun a b => a.1<b.1 ∧ a.2 ≤ b.2) ∧
      ∀ z ∈ F i, 0 ≤ z.2) →
    x = codeNat n++(List.ofFn fun i => codeNat (p i)++codeNat (rel i)++
      listCode (fun z : ℕ × ℚ => codeNat z.1++ratBits z.2) (F i)).flatten →
    ∃ S, generalSchedule p rel S ∧
      r.output=listCode (fun z : Interval n => codeNat z.1.val++codeNat z.2.1++codeNat z.2.2) S ∧
      ∀ T, generalSchedule p rel T → ((scheduleCost F S:ℚ):ℝ) ≤ K*((scheduleCost F T:ℚ):ℝ))

/-- The kth vector is visible only after k earlier full output blocks. Addressed input reads
and emission each cost one word instruction. User code, working memory and random tape persist. -/
inductive StreamWord where | basic (i : WordRAM.Instr) | input (dst ptr : ℕ)
def omvRun {n w} (p : List StreamWord) (M : Fin n → Cube n) (V : Fin n → Cube n) :
    (t : ℕ) → (Fin t → Fin (2^w)) → WordRAM.State w → Option (List (BitVec w))
  | 0,_,_ => none
  | t+1,r,s =>
    let again := omvRun p M V t (fun i => r i.succ)
    match p[s.pc]? with
    | none => none
    | some (.basic _) =>
        let raw := p.map (fun op => match op with | .basic a => a | _ => WordRAM.Instr.jump 0)
        match WordRAM.step raw s with
        | .halt _ => some s.outRev.reverse
        | .go u => again u
        | .draw f => again (f (BitVec.ofNat w (r 0).val))
    | some (.input dst ptr) =>
        let available := ((List.ofFn fun i => WordRAM.words w (V i)).take (s.outRev.length/n+1)).flatten
        again {s with pc:=s.pc+1, reg:=Function.update s.reg dst (BitVec.ofInt w (available.getD (s.reg ptr).toNat 0))}
def TCS6503 : Prop := by
  classical exact ∃ (p : List StreamWord) (ε : ℝ) (B C : ℕ), 0 < ε ∧ ε < 1 ∧ 3 ≤ B ∧
    ∀ n ≥ 2, ∀ M V : Fin n → Cube n, let w := B*WordRAM.clog (n+2); let t := (C+1)*WordRAM.funds n (3-ε)
    let x : List ℤ := (n:ℤ)::(List.ofFn fun i => WordRAM.words w (M i)).flatten
    let run := fun r => omvRun p M V t r (WordRAM.start w x)
    let ans := (List.ofFn fun j => List.ofFn fun i => (decide (∃ k, M i k=true ∧ V j k=true)).toNat).flatten
    (∀ r, (run r).isSome) ∧ 2*Fintype.card (Fin t → Fin (2^w)) ≤ 3*(Finset.univ.filter
      (fun r => ∃ y, run r=some y ∧ y.map BitVec.toNat=ans)).card
end
end Atlas500.GroupC
