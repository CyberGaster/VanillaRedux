# 1.4.0

## General
- Misprint, Scholar, Séance, Sixth Sense, Vagabond and To Do List no longer add new random seeds to the save file on every hand, so the save file no longer grows over a long run.

## Balance
- **8 Ball**: Reworked. It now shows a Tarot card and creates it when the played hand has a scoring 8, up to 2 times per round (must have room). The shown Tarot changes after every played hand.

## Joker Fixes
- **Abstract Joker**: Now copies Jokers that give Mult or Chips for cards held in hand, such as Raised Fist and Shoot the Moon. Before, it copied nothing from them.
- **Ancient Joker**: No longer shown as compatible with Blueprint and Brainstorm, since its effect cannot be copied.
- **Bull**: No longer loses its Chips when money goes past the plain number limit with big number mods.
- **Burnt Joker**:
  - Upgrades the hand only after it is fully scored, so effects like The Flint halving the score count. It could upgrade a hand that was not burning before.
  - Now shows the "Upgrade!" message and shakes while the hand levels up, like in the base game.
- **Cartomancer**: Now creates its Tarot when a Blind is defeated even if Mr. Bones saved the run and Cartomancer stands to the left of it.
- **Chaos the Clown**:
  - Selling one of two Chaos the Clowns after spending all free Rerolls no longer gives a free Reroll back.
  - Free Rerolls from other sources, such as other mods, are no longer erased at the start of each round.
  - Other mods can find Chaos the Clown with `find_joker` again.
  - Now gains its free Reroll after a Boss Blind even if Mr. Bones saved the run and Chaos the Clown stands to the left of it.
- **Chicot**:
  - Disabling the same Boss Blind twice, for example with two Chicots or with Luchador, no longer applies the effect twice. The Wall and Violet Vessel are no longer reduced twice, The Water and The Needle no longer return Discards and Hands twice, and The Manacle no longer gives a permanent extra hand size.
  - When gained during a Boss Blind, for example from The Soul, it now also reduces the required score by 15%, not only disables the Blind.
- **Credit Card**: Buying a card that is free anyway, such as a Planet card or Celestial Pack with Astronomer, no longer uses up the free purchase.
- **Delayed Gratification**:
  - The +50% sell value bonus for defeating a Boss Blind is now calculated from the whole sell value, including the base $1 and bonuses from other effects.
  - The 25% it takes is now rounded to the nearest dollar, with $0.50 rounded up, the same as the Credit Card fee. Before, it was always rounded up, so it took the whole $1 when only $1 was earned.
- **Flower Pot**: Debuffed cards now count for their suit, like in the base game.
- **Ice Cream**: No longer melts while the game is paused.
- **Mr. Bones**:
  - Now saves the run when the score is exactly at the threshold. For example, 990 of 1800 chips at 55% was rounded down by floating point math and did not save.
  - Clearing your debt when it saves the run no longer counts as money earned for Bull and Bootstraps.
- **Pareidolia**: Debuffed cards now also take the chosen face rank for poker hands, the same way debuffed cards keep their rank in the base game.
- **Red Card**: Now predicts the cards drawn on The Serpent correctly. The Serpent always draws 3 cards, even when the hand has less room.
- **Shoot the Moon**: No longer shows "Debuffed!" on debuffed Queens held in hand.
- **Stuntman**:
  - When created on the last hand of a round, for example by Judgement, it no longer adds a hand back when it is removed in the same round.
  - Being debuffed and undebuffed during a round, for example by The Crimson Heart, no longer gives an extra hand. The change only applies from the next round.
- **To Do List**:
  - No longer picks a poker hand that needs more cards than you can play at once, for example a Flush with a 4 card play limit.
  - Consumables used after the Boss Blind is defeated, for example a Planet card on the round summary, no longer count for the finished list.
  - Now gives a new list after the Boss Blind also when the Ante goes back down, for example with Hieroglyph.
- **Walkie Talkie**: Effects from other mods that react to a Joker triggering, such as Joker retriggers, now work again for every Joker.

## Spectral Fixes
- **Ankh** / **Hex**: No longer destroy Jokers that other mods protect from destruction.