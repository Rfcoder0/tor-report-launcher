# Tor Report Launcher

An unofficial Bash utility that opens the CIA's publicly listed reporting page in Tor Browser on Tails, Kali Linux, or Kali under WSL.

## Important

* This project is unofficial and is not affiliated with or endorsed by the CIA, the Tor Project, or GitHub.
* It does not automatically populate or submit reports.
* Users must manually review and submit information through the official website.
* Verify the onion address against the official CIA website before using the script.
* Never commit reports, identities, credentials, evidence, or other sensitive information to this repository.

## Usage

Download the script, then run:

```bash
chmod +x cia_tor_report.sh
./cia_tor_report.sh
```

Available options:

```bash
./cia_tor_report.sh --check
./cia_tor_report.sh --draft
./cia_tor_report.sh --print
./cia_tor_report.sh --help
```

## What it does

* Opens the official reporting page in Tor Browser.
* Detects common Tor Browser installations.
* Supports Windows Tor Browser from Kali WSL.
* Can check whether the onion service is reachable through a local Tor SOCKS proxy.
* Can create a temporary local report outline.

## What it does not do

* It does not fill in forms.
* It does not submit reports automatically.
* It does not conceal unsafe operational practices.
* It does not guarantee anonymity.

## License

Licensed under the MIT License.
