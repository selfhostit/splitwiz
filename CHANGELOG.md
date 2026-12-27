# Changelog

What changed in each release of Splitwiz. Installs update to the newest release; see
[Updating](README.md#updating).

## Unreleased

- CI: github/codeql-action 4.39.7, which fixes GHSA-r4rr-x8p7-qv2x.
- Images are built with the Go version in `backend/go.mod` (now 1.27.5) instead of the
  one in the build image, so a Go security fix reaches the image with the go.mod bump.
- Go 1.27.5 and golang.org/x/net 0.64.0 (with x/crypto 0.60.0, x/sync 0.25.0, x/sys
  0.50.0 and x/text 0.44.0), which fix GO-2026-7037, GO-2026-7038, GO-2026-7039,
  GO-2026-7049, GO-2026-7051 and GO-2026-7052.
- Every published image carries a software bill of materials (SBOM), and an OpenSSF
  Scorecard run checks the repository's security practices every week. Dependabot now
  also keeps the Go, npm and Docker dependencies up to date.
- golang.org/x/net 0.62.0, which fixes GO-2026-6860, with the golang.org/x modules it needs.
- Runs as a normal user (1000:1000, or `PUID`/`PGID`): it starts as root only to give the
  data folder to that user, then switches. An install that keeps an older compose file keeps
  running as root and says so in its log; the installer brings the new compose file.
- The container's filesystem is read-only apart from `pb_data` and `/tmp`.
- SECURITY.md: how to report a problem privately, and how quickly fixes ship.
- Security scans on every pull request and every Monday: CodeQL, govulncheck, Grype (web
  dependencies and the released image), dependency review and gitleaks.

## 1.0.0 (2026-11-04)

- Releases: a `vX.Y.Z` tag publishes `:X.Y.Z`, `:X.Y`, `:X` and `:latest`, and installs follow
  `:latest`, so they only update to a release. `main` publishes `:edge`.
- Every published image has a signed provenance attestation (`gh attestation verify`).
- Security and maintenance section in the README.
