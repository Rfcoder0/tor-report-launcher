# tor-report-launcher
Script for reporting though tor for example easy CIA reporting

cat > README.md <<'EOF'
# Tor Report Launcher

A small Bash utility that opens the publicly listed CIA reporting page
in Tor Browser on Tails, Kali Linux, or Kali under WSL.

## Important

- This project is unofficial and is not affiliated with or endorsed by
  the CIA, the Tor Project, or GitHub.
- It does not automatically submit reports.
- Users must manually review and submit information through the official
  website.
- Verify the destination address against the official CIA website before use.
- Do not commit reports, identities, credentials, or sensitive material to
  this repository.

## Usage

```bash
chmod +x cia_tor_report.sh
./cia_tor_report.sh

./cia_tor_report.sh --check
./cia_tor_report.sh --draft
./cia_tor_report.sh --print
