#!/bin/bash
domain=${1:-google.com}
echo "Target domain is: $domain"

timestamp=$(date +"%Y-%m-%d_%H-%M-%S")
output_dir="recon_${domain}_${timestamp}"

mkdir -p "$output_dir"
echo "Output directory created: $output_dir"
check_tool() {
    if ! command -v "$1" &> /dev/null
    then
        echo "[!] $1 is not installed. Skipping..."
        return 1
    fi
}
echo "[+] Running WHOIS scan..."
if check_tool whois; then
    whois "$domain" > "$output_dir/whois.txt" 2>&1
fi
echo "[+] Running NSLOOKUP scan..."
if check_tool nslookup; then
    nslookup "$domain" > "$output_dir/nslookup.txt" 2>&1
fi
echo "[+] Running TESTSSL scan..."
if [ -f "./testssl.sh" ]; then
    ./testssl.sh "$domain" > "$output_dir/testssl.txt" 2>&1
else
    echo "[!] testssl.sh not found in current directory. Skipping..."
fi
echo "[+] Running AMASS scan..."
if check_tool amass; then
    amass enum -passive -d "$domain" > "$output_dir/amass.txt" 2>&1
fi
echo "[+] Running GOBUSTER scan..."
if check_tool gobuster; then
    gobuster dns -d "$domain" -w /usr/share/wordlists/dirb/common.txt \
    > "$output_dir/gobuster.txt" 2>&1
fi
echo "[✓] Reconnaissance completed. Results saved in $output_dir"




