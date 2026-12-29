# GitProof GitHub Action 🛡️

[![GitHub Marketplace](https://img.shields.io/badge/Marketplace-GitProof%20Action-blue.svg?colorA=24292e&colorB=0366d6&logo=github)](https://github.com/marketplace/actions/gitproof-cryptographic-notarization)
[![License: Open Core / Commercial](https://img.shields.io/badge/License-Open%20Core%20%2F%20Commercial-green.svg)](https://gitproof.legendrail.com)
[![Protocol Spec](https://img.shields.io/badge/RFC%203161-DigiCert%20TSA-gold.svg)](https://gitproof.legendrail.com/docs/rfc3161.html)

**GitProof** cryptographically notarizes your Git repositories in CI/CD using **RFC 3161 trusted atomic timestamps** and **SHA-256 Merkle DAG trees**.

* **Source-Local Privacy:** Hashes your repository locally in CI. Only blind 32-byte digests are submitted to DigiCert public TSAs; source code never leaves your runner.
* **100% Offline Verifiable:** Independent verification requires zero external APIs or proprietary servers.
* **Legal Evidence Exhibits:** Pro tier exports vector PDF certificates with sworn custodian declarations conforming to electronic evidence rules. // CITED — 28 U.S.C. § 1746; Fed. R. Evid. 902

---

## 🚀 Quickstart (Community / Free Tier)

Add this workflow to `.github/workflows/provenance.yml`:

```yaml
name: Provenance Notarization
on:
  push:
    tags: ['v*']
    branches: [main]
  pull_request:

permissions: { contents: read, pull-requests: write }

jobs:
  notarize:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0 # Full Git history recommended

      - name: Seal Release & Stamp PR
        uses: LEGEND-Rail/gitproof-action@v1
        with:
          github-token: ${{ secrets.GITHUB_TOKEN }} # Optional: posts 1-line seal stamp on pull requests
```

This writes a signed `.gitproof/proof.json` and a one-line stamp in the job summary.

![Isometric walled yard with four sheds in a row: install, seal, stamp and certificate, with bridges to the website, the timestamp authority and the pull request](docs/architecture/diagrams/gitproof-action-runner-yard.jpg)

The green platform is your own GitHub runner. The checked-out source code stays there.
Shed 1 gets the program `gproof` from the GitProof website.
Shed 2 makes the hashes on the runner. One hash goes to the timestamp authority and a signed token comes back. The result is `proof.json`.
Shed 3 writes a one-line stamp into the job summary. With a token, and on a pull request event, it also creates or updates one comment.
A pull request from a fork gets a read-only token: the comment is refused and the step fails. If you accept forks, set `pr-comment: 'false'`.
Shed 4 is optional: it makes a PDF certificate when `export-cert` is set.
A licence key is optional. Sheds 2 and 4 use it; with it the certificate has no watermark.

---

## 🏢 Pro / Corporate Sealing (With PDF Exhibit)

To bind commits to your legal corporate entity and automatically export an unwatermarked PDF certificate: // CITED — 28 U.S.C. § 1746; Fed. R. Evid. 902

```yaml
name: Release Sealing
on:
  push:
    tags: ['v*']

jobs:
  seal:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Seal & Export Legal Exhibit
        uses: LEGEND-Rail/gitproof-action@v1
        with:
          entity: 'Acme Software Technologies LLC'
          custodian-title: 'VP of Engineering'
          jurisdiction: 'Delaware, USA'
          export-cert: 'dist/authorship-certificate.pdf'
          license-key: ${{ secrets.GITPROOF_KEY }}

      - name: Upload Certificate Artifact
        uses: actions/upload-artifact@v4
        with:
          name: legal-provenance-certificate
          path: dist/authorship-certificate.pdf
```

---

## ⚙️ Inputs

| Input | Required | Default | Description |
| :--- | :---: | :---: | :--- |
| `version` | No | `latest` | Version of GitProof CLI to install (e.g. `v1.0.30`) |
| `dir` | No | `.` | Working directory containing the Git repository |
| `out` | No | `.gitproof/proof.json` | Path where the attestation record should be saved |
| `entity` | No | `""` | Corporate legal entity / LLC name for binding |
| `export-cert` | No | `""` | Optional output file path for vector PDF certificate |
| `custodian-title` | No | `""` | Printed title for custodian declaration |
| `jurisdiction` | No | `""` | Jurisdiction / location for declaration |
| `license-key` | No | `""` | Pro/Team offline Ed25519 token (`GITPROOF_KEY`) |
| `pr-comment` | No | `'true'` | Post or update one-line seal stamp (`sealed <UTC> · root <short-root>`) on pull requests |
| `github-token` | No | `""` | `GITHUB_TOKEN` with `pull-requests:write` for PR seal comments |
| `args` | No | `""` | Additional raw arguments passed to `gproof seal` |

---

## 📤 Outputs

| Output | Description |
| :--- | :--- |
| `proof-file` | Path to the generated `.gitproof/proof.json` file |
| `cert-file` | Path to the exported PDF certificate (if `export-cert` was set) |
| `stamp` | One-line cryptographic seal stamp (`sealed <UTC> · root <short-root>`) |

---

## 🔍 Independent Offline Verification

Any third party can audit and verify your proof locally without an account or internet access:

```bash
# Verify using official GitProof CLI:
gproof verify --proof .gitproof/proof.json

# Or using the standalone open-source verifier:
gproof-verify --proof .gitproof/proof.json
```

---

## 📄 License & Commercial Keys

* **Community CLI:** Free forever under open-source evaluation terms.
* **Pro & Team Licenses:** Offline, non-phoning Ed25519 tokens for automated CI/CD and unwatermarked exhibits available at [gitproof.legendrail.com](https://gitproof.legendrail.com/#pricing).
* © 2026 [LEGEND Rail LLC](https://legendrail.com).
