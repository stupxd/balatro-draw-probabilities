
-- factorial - n!
local function fac(n)
  local res = 1
  for i=2,n do
    res = res*i
  end
  return res
end

-- Binomial coefficient
local function bin(x, y)
  return fac(x) / (fac(y) * fac(x-y))
end

-- Probability of drawing x cards, 
-- ds - deck size,
-- ctd - cards to draw,
-- uc - useful cards
local function pr_x(x, ds, ctd, uc)
  ctd = math.min(ds, ctd)
  if x > ctd then return 0 end
  if x > uc then return 0 end
  
  return bin(uc,x)*bin(ds-uc, ctd-x)
          / bin(ds, ctd)
end

-- Probability of drawing x cards in specific amount of discards
-- hs - hand size
-- cn - cards needed
-- ch - cards have
-- uc - useful cards
-- ds - deck size,
-- forced_ctd - forced # cards to draw (serpent)
function BalatroCalculator.discard_probability(hsOrArgs, _cn, _ch, _uc, _ds, _discards, _forced_ctd)
  local args = type(hsOrArgs) == "table" and hsOrArgs or {}
  
  local hs = assert(args.hand_size or hsOrArgs, "Missing hand_size option")
  local cn = assert(args.cards_needed or _cn, "Missing cards_needed option")
  local ch = assert(args.cards_have or _ch, "Missing cards_have option")
  local uc = assert(args.useful_cards_in_deck or _uc, "Missing useful_cards_in_deck option")
  local ds = assert(args.cards_in_deck or _ds, "Missing cards_in_deck option")
  local discards = assert(args.discards or _discards, "Missing discards option")

  local forced_ctd = args.forced_draw_limit or _forced_ctd
  
  local ctd =  forced_ctd and forced_ctd or math.min(5, hs-ch)
  ctd = math.min(ds, ctd)
  if ch >= cn then return 1 end
  if ctd <= 0 then return 0 end
  if discards<=0 then return 0 end
  if cn-ch > uc then return 0 end

  local pr = 0
  -- With only 1 discard, we don't need to account for more draws
  if discards == 1 then
    for i = cn-ch, ctd do
      pr = pr + pr_x(i, ds, ctd, uc)
    end
    return pr
  end

  -- Account for every combination of drawing x on this discard and y with remaining ones.
  -- Account for chance to draw more than needed.
  for i=0, ctd do
    pr = pr+ pr_x(i, ds, ctd, uc) *
        BalatroCalculator.discard_probability(hs, cn, ch+i, uc-i, ds-ctd,discards-1,forced_ctd)
  end

  return pr
end

local function fmt(num)
  return string.format("%.2f%%", num*100)
end

-- Example usage

print("straight in 5 "..fmt(BalatroCalculator.discard_probability {
      hand_size = 8,
      cards_needed = 5,
      cards_have = 4,
      useful_cards_in_deck = 4,
      cards_in_deck = 44,
      discards = 5,
}))
print("full house "..fmt(BalatroCalculator.discard_probability {
      hand_size = 8,
      cards_needed = 5,
      cards_have = 4,
      useful_cards_in_deck = 4,
      cards_in_deck = 39,
      discards = 4,
}))
print("flush hearts/diamonds "..fmt(BalatroCalculator.discard_probability {
      hand_size = 8,
      cards_needed = 5,
      cards_have = 2,
      useful_cards_in_deck = 11,
      cards_in_deck = 39,
      discards = 4,
}))

