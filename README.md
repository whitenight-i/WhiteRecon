# WhiteRecon 🕷️

**WhiteRecon** is an automated web application reconnaissance tool for bug bounty hunters and penetration testers.
Give it one domain, and it runs a full recon pipeline. It finds subdomains, checks which hosts are live, crawls them
for URLs, and pulls out JavaScript files, leaked secrets and parameter URLs, all in one organized output folder.

> One command. Four phases. Ready-to-test attack surface.

---

## ✨ Features

- 🔧 **Auto-installer**: checks for every required tool and installs any missing one with `go install` (`@latest`)
- 🌐 **Subdomain enumeration**: combines **Amass** (passive), **Subfinder** and **Assetfinder**, then de-duplicates the results
- ⚡ **Live host probing**: **httpx** with 100 threads, plus status code, page title and tech stack detection
- 🕸️ **Crawling and URL gathering**: **Katana** (JS crawling, depth 3, high concurrency) plus **Waybackurls** for archived URLs
- 🔑 **JS secret hunting**: extracts `.js` / `.json` files and scans them for API keys and tokens with **Mantra**
- 🎯 **Parameter discovery**: collects every URL with query parameters, ready for XSS, SQLi, SSRF and IDOR testing
- 📂 **Clean output**: results for each target are saved in `~/<target>/`

---

## 🔄 Workflow

```
Target domain
   │
   ├─ Phase 1: Subdomain Enumeration   → amass + subfinder + assetfinder → all_subdomains.txt
   ├─ Phase 2: Live Probing            → httpx → live_fullinfo.txt / live_subdomains.txt
   ├─ Phase 3: Crawling & URLs         → katana + waybackurls → katana.txt / wayback.txt
   └─ Phase 4: JS & Secret Hunting     → mantra → Js/mantra.txt  |  Paramurls/params.txt
```

---

## 📦 Requirements

- Linux (Kali, Parrot, Ubuntu) or WSL
- `bash`
- **Go** (1.21 or newer) installed and on your `PATH`
- Internet connection

The script installs these tools for you if they are missing:

| Tool | Purpose |
|------|---------|
| [amass](https://github.com/owasp-amass/amass) | Passive subdomain enumeration |
| [subfinder](https://github.com/projectdiscovery/subfinder) | Subdomain discovery |
| [assetfinder](https://github.com/tomnomnom/assetfinder) | Related domains and subdomains |
| [anew](https://github.com/tomnomnom/anew) | De-duplicated output |
| [httpx](https://github.com/projectdiscovery/httpx) | Live host probing and tech detection |
| [katana](https://github.com/projectdiscovery/katana) | Fast web crawling |
| [waybackurls](https://github.com/tomnomnom/waybackurls) | Archived URLs from the Wayback Machine |
| [mantra](https://github.com/Brosck/mantra) | Secret and API key detection in JS files |

---

## 🚀 Installation

```bash
git clone https://github.com/whitenight-i/WhiteRecon.git
cd WhiteRecon
chmod +x recon.sh
```

## 📄 Usage

```bash
./recon.sh
```

Then enter your target when asked:

```
[?] Input Target
Domain: example.com
```

---

## 📁 Output Structure

```
~/example.com/
├── amass.txt
├── subfinder.txt
├── assetfinder.txt
├── all_subdomains.txt      # all unique subdomains
├── live_fullinfo.txt       # live hosts with status, title, tech
├── live_subdomains.txt     # live hosts only
├── katana.txt              # crawled URLs
├── wayback.txt             # archived URLs
├── Js/
│   ├── javascript.txt      # JS / JSON file URLs
│   └── mantra.txt          # possible leaked secrets
└── Paramurls/
    └── params.txt          # URLs with parameters
```

---

## 💡 Next Steps After Recon

- Review `Js/mantra.txt` for exposed API keys and tokens
- Feed `Paramurls/params.txt` into XSS, SQLi or SSRF testing (for example, [WhiteXSS](https://github.com/whitenight-i/WhiteXSS))
- Check `live_fullinfo.txt` for interesting tech stacks, admin panels and 403 / 500 responses

---

## ⚠️ Disclaimer

This tool is for **educational purposes and authorized security testing only**.
Only scan targets you own or have explicit permission to test, such as in-scope bug bounty programs.
The author is not responsible for any misuse.

---

## 🧑‍💻 Author

**Velladurai K** (whitenight): Ethical Hacker & Bug Bounty Hunter

- GitHub: [whitenight-i](https://github.com/whitenight-i)
- LinkedIn: [velladurai-k-white](https://www.linkedin.com/in/velladurai-k-white)

> *"Think like an attacker. Work like a defender."*
