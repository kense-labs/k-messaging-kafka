---- MODULE Contract ----
\* sync: 42cafa455510a8a96b82f9a80be556ae5d711d7c
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@42cafa4
\* anchor accepted: verification/model.k:5@42cafa4
\* anchor post: verification/model.k:5@42cafa4
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,3,5,6,8,9}
Observed == {2,3,5,6,8,9}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@42cafa4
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
