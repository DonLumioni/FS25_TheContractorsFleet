# Review branch: Fleet 0.0.3.1 (test build)

0.0.3.0 with the new mod icon and version number. Nothing else changed. Linear: CH-137. Not accepted, not released, not tried in the game yet.

- Test package: `FS25_TheContractorsFleet.zip` 0.0.3.1, SHA-256 `23c7d637aaebfc4ffa1d680924499e0f4ac61796a37800fb97571c062018ceb0`
- Rollback: 0.0.3.0, SHA-256 `327a9ee83adf7aea715a639a81597d9b451673937a8fdac5368cee37a31c104b`, which `main` matches file for file.

`source/` is the complete package, byte for byte; `SHA256SUMS` lists its files. `tools/mod-icons.js` draws the icon (Poppins font, licence beside it) and replaces `tools/icon.py`. `tools/test.py` passes.

To test in the game: spray jobs at the booth in a Yard 0.3.9.5 workshop.
