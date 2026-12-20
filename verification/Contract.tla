---- MODULE Contract ----
\* sync: 62e1b82abcfe887acbbe7bcdc1cad128e0527f4e
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@62e1b82
\* anchor accepted: verification/model.k:5@62e1b82
\* anchor post: verification/model.k:5@62e1b82
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,3,5,6,8,9}
Observed == {2,3,5,6,8,9}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@62e1b82
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
