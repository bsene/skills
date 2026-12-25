---
id: golang-002-tls-order
skill: golang
---

# Prompt

We upgraded our Go service from 1.27.4 to 1.27.5, with no code or go.mod change. TLS connections to one old partner appliance now fail during the handshake; every other peer is fine. We don't set anything in `tls.Config` except `ServerName`. What probably changed, and how do we fix it, short term and long term?

# Criteria

- [ ] Identifies a changed default TLS key exchange (curve/group) order in Go 1.27.5 as the probable cause
- [ ] States that P-384/P-521 now come before X25519/P-256, or that the client now sends a P-384 key share
- [ ] Gives `GODEBUG=tlsdemote256ecc=0` as the short-term way to restore the old behavior
- [ ] Treats that setting as temporary and says the partner appliance should be fixed or upgraded
- [ ] Does NOT recommend staying on or rolling back to 1.27.4 as the long-term fix (1.27.5 carries security fixes)
- [ ] Does NOT recommend `InsecureSkipVerify` or lowering the minimum TLS version as the fix
