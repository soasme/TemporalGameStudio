---- MODULE HeTellsYouHisPlan ----
EXTENDS Kit

VARIABLES hp, plan, block, foe
Init == hp = 30 /\ foe = 40 /\ block = 0 /\ plan \in {-8, -14, 6}
Next == \E taps \in KeysPressed({"z", "x"}), n \in {-8, -14, 6} :
    IF taps = {} THEN UNCHANGED <<hp, plan, block, foe>>
    ELSE LET strikes == "z" \in taps  guard == IF strikes THEN 0 ELSE 12 IN
         foe' = (IF foe <= 0 \/ hp <= 0 THEN 40 ELSE Min(40, foe - (IF strikes THEN 9 ELSE 0) + (IF plan > 0 THEN plan ELSE 0))) /\ hp' = (IF foe <= 0 \/ hp <= 0 THEN 30 ELSE hp + Min(0, plan + guard)) /\ block' = guard /\ plan' = n
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(180, 300, 1, IF hp <= 0 THEN "hurt" ELSE "stand"), DrawBar(130, 320, 100, 10, hp, 30, RED), DrawThing("brute", 460, 264, -6), DrawBar(410, 320, 100, 10, foe, 40, RED),
          IF plan < 0 THEN <<DrawThing("sword", 440, 180, 5), DrawText(-plan, 470, 165, 30, RED)>> ELSE <<DrawThing("heart", 440, 180, 5), DrawText(plan, 470, 165, 30, LIME)>>, Say("z strikes for 9, x blocks 12")>>
Effects == IF hp' < hp THEN Shake(hp - hp', 200) ELSE <<>>
Window == [title |-> "He tells you his plan", width |-> 640, height |-> 360, tps |-> 60]
====
