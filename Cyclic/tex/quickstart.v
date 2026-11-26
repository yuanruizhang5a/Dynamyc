(* SPDX-License-Identifier: LGPL-2.1-only
   Licensed under GNU LGPL version 2.1 only; https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html . See LICENSE at repository root. *)
From Stdlib Require Import List Arith Lia String.
From CyclistRocq.Cyclic Require Import Relations Framework.

Import ListNotations.
Open Scope string_scope.

(** A one-judgment theory. Worlds supply the induction parameter. *)
Module AdditionTheory <: THEORY.
  Definition World := nat.
  Definition Judgment := unit.
  Definition Sequent := World -> Prop.
  Definition judgment_eqb (_ _ : Judgment) : bool := true.
  Definition backlink_eqb := judgment_eqb.
  Definition denote (_ : Judgment) (n : World) : Prop := n + 0 = n.
  Definition tags (_ : Judgment) : list nat := [0].
  Definition rank (_ : Judgment) (n : World) (_ : nat) : nat := n.
End AdditionTheory.

Module C := Make AdditionTheory.
Import C.

Definition decreasing_edge : edge_info :=
  {| edge_valid := [(0, 0)]; edge_progress := [(0, 0)] |}.

Definition staying_edge : edge_info :=
  {| edge_valid := [(0, 0)]; edge_progress := [] |}.

Definition peel_premise : premise :=
  {| premise_judgment := tt; premise_edge := decreasing_edge |}.

Definition repeat_premise : premise :=
  {| premise_judgment := tt; premise_edge := staying_edge |}.

(** The local countermodel operation contains the induction step and base case,
    rather than a prior proof of the universally quantified goal. *)
Lemma peel_counter n :
  ~ (n + 0 = n) -> { m : nat | ~ (m + 0 = m) /\ m < n }.
Proof.
  intro Hbad. destruct n as [|n].
  - exfalso. apply Hbad. reflexivity.
  - exists n. split.
    + intro H. apply Hbad. simpl. now rewrite H.
    + lia.
Defined.

Definition peel_rule : rule_instance.
Proof.
  refine {| rule_name := "peel"; rule_conclusion := tt;
            rule_premises := [peel_premise] |}.
  - intro H. apply (H peel_premise). simpl; auto.
  - intros w Hbad.
    destruct (peel_counter w Hbad) as [w' [Hbad' Hlt]].
    exists 0, peel_premise, w'.
    split; [reflexivity|]. split; [exact Hbad'|].
    split; intros a b _; cbn; lia.
Defined.

Definition repeat_rule : rule_instance.
Proof.
  refine {| rule_name := "repeat"; rule_conclusion := tt;
            rule_premises := [repeat_premise] |}.
  - intro H. apply (H repeat_premise). simpl; auto.
  - intros w Hbad. exists 0, repeat_premise, w.
    split; [reflexivity|]. split; [exact Hbad|].
    split.
    + intros a b _. apply Nat.le_refl.
    + intros a b H. inversion H.
Defined.

(** Node 0 decreases rank on its edge to 1; node 1 returns to 0 without
    changing the world. The backlink has a different source and target. *)
Definition demo_build : build_state :=
  run_script tt [ApplyRule 0 peel_rule; AddBacklink 1 0 repeat_rule].

Definition demo_graph : graph := built_graph demo_build.

Definition demo_witness : trace_witness :=
  {| witness_tag := fun _ => Some 0;
     witness_potential := fun i => match i with 0 => 0 | _ => 1 end |}.

Example demo_script_succeeds : build_ok demo_build = true.
Proof. vm_compute; reflexivity. Qed.

Example demo_raw_check : raw_check demo_graph demo_witness = true.
Proof. vm_compute; reflexivity. Qed.

(** Supply the semantic bridge directly for this two-node graph. *)
Definition demo_certificate : certificate.
Proof.
  refine {| cert_graph := demo_graph; cert_witness := demo_witness |}.
  - cbn. lia.
  - reflexivity.
  - intros i w Hi _.
    change (i < 2) in Hi.
    destruct i as [|[|i]]; try reflexivity; lia.
  - intros i w Hi Hbad.
    change (i < 2) in Hi.
    destruct i as [|[|i]]; try lia.
    + destruct (peel_counter w Hbad) as [w' [Hbad' Hlt]].
      exists 1, w', decreasing_edge.
      split.
      * eexists. split; [reflexivity|]. simpl; auto.
      * split; [cbn; lia|]. split; [exact Hbad'|].
        split; intros a b _; cbn; lia.
    + exists 0, w, staying_edge.
      split.
      * eexists. split; [reflexivity|]. simpl; auto.
      * split; [cbn; lia|]. split; [exact Hbad|].
        split.
        -- intros a b _. apply Nat.le_refl.
        -- intros a b H. inversion H.
  - intros i j e Hedge _.
    destruct Hedge as [nd [Hnode Hedge]].
    destruct i as [|[|i]]; cbn in Hnode.
    + inversion Hnode; subst nd.
      change (In (j, e) [(1, decreasing_edge)]) in Hedge.
      destruct Hedge as [Hedge|[]]. inversion Hedge; subst.
      cbn. split; auto.
    + inversion Hnode; subst nd.
      change (In (j, e) [(0, staying_edge)]) in Hedge.
      destruct Hedge as [Hedge|[]]. inversion Hedge; subst.
      cbn. split; auto.
    + destruct i; discriminate.
Defined.

Theorem addition_zero_from_cycle : forall n : nat, n + 0 = n.
Proof.
  exact (certificate_sound demo_certificate demo_raw_check).
Qed.

(** A staying backlink needs potential descent, even when another edge in
    the cycle is progressing. *)
Definition flat_witness : trace_witness :=
  {| witness_tag := fun _ => Some 0; witness_potential := fun _ => 0 |}.

Example flat_witness_is_rejected :
  witness_check demo_graph flat_witness = false.
Proof. vm_compute; reflexivity. Qed.

Example open_root_is_rejected : structural_check (start_graph tt) = false.
Proof. vm_compute; reflexivity. Qed.

Example self_backlink_is_rejected :
  graph_add_backlink (start_graph tt) 0 0 repeat_rule = None.
Proof. reflexivity. Qed.

Definition failed_build : build_state :=
  run_script tt [ApplyRule 9 peel_rule; ApplyRule 0 peel_rule].

Example script_failure_is_sticky :
  build_ok failed_build = false /\ built_graph failed_build = start_graph tt.
Proof. split; reflexivity. Qed.

Print Assumptions addition_zero_from_cycle.
