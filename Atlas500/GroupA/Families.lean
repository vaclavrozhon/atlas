import Std

namespace AtlasA.Families
/-! A single carrier packages contexts, substitutions, types and terms. The
four predicates select their fibers. Operations outside their typed domains are
irrelevant; any set-based category with families can use their disjoint union
with a dummy element as its carrier. -/
structure CWF (X : Type) where
  ctx : X → Prop
  arr : X → X → X → Prop
  ty : X → X → Prop
  tm : X → X → X → Prop
  one : X
  bang : X → X
  id : X → X
  comp : X → X → X
  subTy : X → X → X
  subTm : X → X → X
  ext : X → X → X
  proj : X → X → X
  last : X → X → X
  pair : X → X → X → X → X
  op : Nat → X → List X → X

def cwf {X} (M : CWF X) :=
  M.ctx M.one ∧
  (∀ Γ, M.ctx Γ → M.arr Γ M.one (M.bang Γ) ∧ M.arr Γ Γ (M.id Γ) ∧
    ∀ t, M.arr Γ M.one t → t=M.bang Γ) ∧
  (∀ Γ Δ σ, M.arr Δ Γ σ → M.ctx Γ ∧ M.ctx Δ ∧ M.comp (M.id Γ) σ=σ ∧ M.comp σ (M.id Δ)=σ) ∧
  (∀ Γ Δ Θ σ τ, M.arr Δ Γ σ → M.arr Θ Δ τ → M.arr Θ Γ (M.comp σ τ) ∧
    ∀ Z ρ, M.arr Z Θ ρ → M.comp (M.comp σ τ) ρ=M.comp σ (M.comp τ ρ)) ∧
  (∀ Γ A, M.ty Γ A → M.ctx Γ ∧ M.subTy A (M.id Γ)=A ∧ M.ctx (M.ext Γ A) ∧
    M.arr (M.ext Γ A) Γ (M.proj Γ A) ∧ M.tm (M.ext Γ A) (M.subTy A (M.proj Γ A)) (M.last Γ A) ∧
    ∀ Δ σ, M.arr Δ Γ σ → M.ty Δ (M.subTy A σ) ∧
      ∀ Θ τ, M.arr Θ Δ τ → M.subTy (M.subTy A σ) τ=M.subTy A (M.comp σ τ)) ∧
  (∀ Γ A a, M.tm Γ A a → M.ty Γ A ∧ M.subTm a (M.id Γ)=a ∧
    ∀ Δ σ, M.arr Δ Γ σ → M.tm Δ (M.subTy A σ) (M.subTm a σ) ∧
      ∀ Θ τ, M.arr Θ Δ τ → M.subTm (M.subTm a σ) τ=M.subTm a (M.comp σ τ)) ∧
  (∀ Γ A Δ σ a, M.ty Γ A → M.arr Δ Γ σ → M.tm Δ (M.subTy A σ) a →
    M.arr Δ (M.ext Γ A) (M.pair Γ A σ a) ∧ M.comp (M.proj Γ A) (M.pair Γ A σ a)=σ ∧
    M.subTm (M.last Γ A) (M.pair Γ A σ a)=a) ∧
  ∀ Γ A Δ δ, M.ty Γ A → M.arr Δ (M.ext Γ A) δ →
    M.pair Γ A (M.comp (M.proj Γ A) δ) (M.subTm (M.last Γ A) δ)=δ

/-! An operation's parameters may be types or terms in finite extensions of
its current context. The finite expressions below describe its arity, result
and judgmental equations. They are interpreted in the CWF itself. -/
mutual
  inductive Expr where
    | var (i : Nat) | par (i : Nat) (args : Args) | op (i : Nat) (args : Args) | scope (A body : Expr)
  inductive Args where | nil | cons (x : Expr) (ys : Args)
end
structure Param (X : Type) where
  domains : List X
  isType : Bool
  value : X
def extend {X} (M : CWF X) (Γ σ : X) : List X → List X → X
  | A::As,x::xs => extend M (M.ext Γ A) (M.pair Γ A σ x) As xs
  | _,_ => σ
mutual
  def Expr.eval {X} (M : CWF X) (Γ Δ σ : X) (env : List X) (params : List (Param X)) : Expr → X
    | .var i => env.getD i M.one
    | .par i args =>
      match params[i]? with
      | none => M.one
      | some v => let m := extend M Γ σ v.domains (args.eval M Γ Δ σ env params)
                  if v.isType then M.subTy v.value m else M.subTm v.value m
    | .op i args => M.op i Δ (args.eval M Γ Δ σ env params)
    | .scope A body =>
      let B := A.eval M Γ Δ σ env params
      let π := M.proj Δ B
      body.eval M Γ (M.ext Δ B) (M.comp σ π) (M.last Δ B::env.map (M.subTm · π)) params
  def Args.eval {X} (M : CWF X) (Γ Δ σ : X) (env : List X) (params : List (Param X)) : Args → List X
    | .nil => []
    | .cons x xs => x.eval M Γ Δ σ env params :: xs.eval M Γ Δ σ env params
end
abbrev Term := Nat → Expr
def bvar (level : Nat) : Term := fun d => .var (d-level-1)
def exprs (xs : List Term) (d : Nat) := xs.foldr (fun t l => .cons (t d) l) Args.nil
def param (i : Nat) (xs : List Term := []) : Term := fun d => .par i (exprs xs d)
def op (i : Nat) (xs : List Term) : Term := fun d => .op i (exprs xs d)
def bind (A : Term) (B : Term → Term) : Term := fun d => .scope (A d) (B (bvar d) (d+1))
inductive Spec where
  | type | term (T : Term) | over (A : Term) (next : Term → Spec)
def Spec.compile : Spec → Nat → List Expr × Option Expr
  | .type,_ => ([],none) | .term t,d => ([],some (t d))
  | .over A next,d =>
    let (es,ty) := (next (bvar d)).compile (d+1)
    (A d::es,ty)
def extendDomains {X} (M : CWF X) (Γ : X) (params : List (Param X)) :
    List Expr → X → X → List X → List X × X × X × List X
  | [],Δ,σ,v => ([],Δ,σ,v)
  | a::as,Δ,σ,v =>
    let ty := a.eval M Γ Δ σ v params
    let π := M.proj Δ ty
    let (rest,Θ,τ,w) := extendDomains M Γ params as (M.ext Δ ty) (M.comp σ π) (M.last Δ ty::v.map (M.subTm · π))
    (ty::rest,Θ,τ,w)
def telescopeGood {X} (M : CWF X) : X → List X → Prop
  | _,[] => True | Γ,A::As => M.ty Γ A ∧ telescopeGood M (M.ext Γ A) As
def parameters {X} (M : CWF X) (Γ : X) :
    List Spec → List X → List (Param X) → Option (List (Param X)) → Prop
  | [],[],ps,r => r=some ps
  | spec::ss,x::xs,ps,r =>
    let (binders,target) := spec.compile 0
    let (fields,Δ,σ,env) := extendDomains M Γ ps binders Γ (M.id Γ) []
    telescopeGood M Γ fields ∧ (match target with
    | none => M.ty Δ x | some t => M.tm Δ (t.eval M Γ Δ σ env ps) x) ∧
      parameters M Γ ss xs (ps++[⟨fields,target.isNone,x⟩]) r
  | _,_,_,_ => False
def liftSub {X} (M : CWF X) : List X → X → X → X → X
  | [],_,_,σ => σ
  | A::As,Γ,Δ,σ =>
    let B := M.subTy A σ
    liftSub M As (M.ext Γ A) (M.ext Δ B) (M.pair Γ A (M.comp σ (M.proj Δ B)) (M.last Δ B))
def getAlong {X} (M : CWF X) (Γ Δ σ : X) (v : Param X) :=
  let m := liftSub M v.domains Γ Δ σ
  if v.isType then M.subTy v.value m else M.subTm v.value m
def operation {X} (M : CWF X) (tag : Nat) (inputs : List Spec) (res : Option Term) :=
  ∀ Γ, M.ctx Γ → ∀ xs ps, parameters M Γ inputs xs [] (some ps) →
    let v := M.op tag Γ xs
    (match res with | none => M.ty Γ v | some t => M.tm Γ ((t 0).eval M Γ Γ (M.id Γ) [] ps) v) ∧
    ∀ Δ σ, M.arr Δ Γ σ → M.op tag Δ (ps.map (getAlong M Γ Δ σ)) =
      if res.isNone then M.subTy v σ else M.subTm v σ
def equation {X} (M : CWF X) (inputs : List Spec) (lhs rhs : Term) :=
  ∀ Γ, M.ctx Γ → ∀ xs ps, parameters M Γ inputs xs [] (some ps) →
    (lhs 0).eval M Γ Γ (M.id Γ) [] ps=(rhs 0).eval M Γ Γ (M.id Γ) [] ps
end AtlasA.Families
