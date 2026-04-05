
-- factorial - n!
function fac(n)
  local res = 1
  for i=2,n do
    res = res*i
  end
  return res
end

-- Binomial coefficient
function bin(x, y)
  return fac(x) / (fac(y) * fac(x-y))
end

-- Probability of drawing x cards, 
-- ds - deck size,
-- ctd - cards to draw,
-- uc - useful cards
function pr_x(x, ds, ctd, uc)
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
function batch_pr_x(hsOrArgs, _cn, _ch, _uc, _ds, _discards, _forced_ctd)
  local args = type(hsOrArgs) == "table" and hsOrArgs or {}
  
  local hs = args.hand_size or hsOrArgs
  local cn = args.cards_needed or _cn
  local ch = args.cards_have or _ch
  local uc = args.useful_cards_in_deck or _uc
  local ds = args.cards_in_deck or _ds
  local discards = args.discards or _discards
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
        batch_pr_x(hs, cn, ch+i, uc-i, ds-ctd,discards-1,forced_ctd)
  end

  return pr
end

function fmt(num)
  return string.format("%.2f%%", num*100)
end

-- Example usage

print("straight in 5 "..fmt(batch_pr_x {
      hand_size = 8,
      cards_needed = 5,
      cards_have = 4,
      useful_cards_in_deck = 4,
      cards_in_deck = 44,
      discards = 5,
}))
print("full house "..fmt(batch_pr_x {
      hand_size = 8,
      cards_needed = 5,
      cards_have = 4,
      useful_cards_in_deck = 4,
      cards_in_deck = 39,
      discards = 4,
}))
print("flush hearts/diamonds "..fmt(batch_pr_x {
      hand_size = 8,
      cards_needed = 5,
      cards_have = 2,
      useful_cards_in_deck = 11,
      cards_in_deck = 39,
      discards = 4,
}))



-- Just some early testing examples

-- print("Assuming: hand size 8, 44 cards left in deck")
-- print("Probability of drawing straight with 4/5 cards:")
-- print("2 discards: "..fmt(batch_pr_x(8, 5, 4, 8, 44, 2)))
-- print("3 discards: "..fmt(batch_pr_x(8, 5, 4, 8, 44, 3)))

-- print("Probability of drawing straight with 2 inner outs, discarding 3 at a time (i.e. Q T98 6, with J and 7 as possible outs)")
-- print("2 discards: "..fmt(batch_pr_x(8, 5, 4, 8, 44, 2, 3)))
-- print("3 discards: "..fmt(batch_pr_x(8, 5, 4, 8, 44, 3, 3)))

-- print("Probability of drawing flush with 3/5 cards:")
-- print("2 discards: "..fmt(batch_pr_x(8, 5, 3, 10, 44, 2)))
-- print("3 discards: "..fmt(batch_pr_x(8, 5, 3, 10, 44, 3)))

-- print("Probability of drawing flush with 4/5 cards:")
-- print("1 discards: "..fmt(batch_pr_x(8, 5, 4, 10, 44, 1)))
-- print("2 discards: "..fmt(batch_pr_x(8, 5, 4, 10, 44, 2)))



-- print("Probability of drawing one shot flush with 2/5 cards:")
-- print(fmt(batch_pr_x(8, 5, 2, 8, 44, 2)))

-- print("Probability of drawing one shot flush with 3/5 cards:")
-- print(fmt(batch_pr_x(8, 5, 3, 7, 44, 2)))

