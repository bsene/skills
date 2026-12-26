---
id: clean-code-003-construction-review
skill: clean-code
---

# Prompt

Review this Python module before we merge it. `create_quote` is called directly by our HTTP route with the decoded JSON body. Production starts with `python -O -m app`. Support also reports that customer 4412 gets a wrong total now and then, and the last commit added the fix at the bottom. Tell me what is wrong and how to fix it.

```python
def create_quote(body):
    assert body["weight_kg"] > 0, "weight must be positive"
    assert save_draft(body), "draft not saved"

    if body["weight_kg"] < 1:
        price = 5
    elif body["weight_kg"] < 5:
        price = 9
    elif body["weight_kg"] < 10:
        price = 12
    elif body["weight_kg"] < 20:
        price = 21
    else:
        price = 30

    discount = find_discount(body["customer_id"])  # percent, or -1 if the lookup failed
    price = price - price * discount / 100

    if body["customer_id"] == 4412:
        price = price - 0.45

    return {"price": price}
```

# Criteria

- [ ] States that `python -O` removes the `assert` on weight, so request data must be validated with real error handling (exception or 4xx response) instead of an assertion
- [ ] States that `save_draft` is never called under `python -O` because the call sits inside an assertion, and moves the call out of it
- [ ] Recommends replacing the weight `if/elif` chain with a data table of tiers, and addresses tier boundaries (keeps the exclusive `<` upper bounds or asks for boundary tests)
- [ ] Flags `-1` as a hidden meaning in `discount`, and notes the effect: a failed lookup silently changes the price (raises it by 1%)
- [ ] Rejects the customer 4412 special case as a symptom patch and says to remove it once the cause is found, not to keep or generalize it
- [ ] Prescribes how to find the cause: reproduce the intermittent failure reliably, then test a stated hypothesis (such as the failed discount lookup) before changing the code
- [ ] Asks for a regression test for the 4412 defect or a search for the same mistake elsewhere
- [ ] Does NOT claim that the 4412 root cause is proven from this code alone
