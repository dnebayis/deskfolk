# Risk Register

Deskfolk can fail through contract bugs, reserve exhaustion, token volatility, lack of trading
volume, ETF issuer/custodian failure, transfer restrictions, regulatory action, slippage, oracle or
API errors, sequencer downtime, admin compromise, or user error. Testnet mocks do not prove that a
mainnet ETF can be bought, held by a contract, transferred, or redeemed. Mainnet integration must
be revalidated immediately before launch.

The public frontend is indexer-free and reconstructs ownership from RPC logs. A rate-limited,
misconfigured or unavailable RPC can temporarily hide portraits without changing ownership. A
browser-exposed provider URL cannot be kept secret; production credentials must be restricted by
origin and quota. Pending portrait art is also expected until a separate permissionless reveal
transaction succeeds.

The current testnet has validated contracts and local/fork invariants, but the corrected canonical
suite has not yet completed its full public economic flow or its real-clock 24-hour, term-plus-grace
and 30-day boundaries. Earlier successful flows belong to superseded deployments and are evidence,
not a substitute for the remaining canonical-suite checks.
